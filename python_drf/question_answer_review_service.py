from typing import TYPE_CHECKING

from django.conf import settings
from django.utils.translation import gettext_lazy as _
from rest_framework import status

from apps.account.user.models import UserProfileModel
from apps.common.api_validations.errors.safety_message_error_api_exception import (
    safety_message_error_api_exception,
)
from apps.common.api_validations.errors.service_invalid_user_input_error_api_exception import (
    ServiceInvalidUserInputErrorAPIException,
)
from apps.common.api_validations.message_error_api_exception import MessageErrorAPIException
from apps.common.celery.celery_task_runner import run_celery_task
from apps.common.dto.integration_language_payload_dto import IntegrationLanguagePayloadDto
from apps.common.integrations.exceptions.integration_safety_exception import (
    IntegrationSafetyException,
)
from apps.common.services.accuracy_percentage_service import AccuracyPercentageService
from apps.exercises.question_answer.celery_tasks.question_answer_review_create_report_celery_task import (
    question_answer_review_create_report_celery_task,
)
from apps.exercises.question_answer.dto.question_answer_review_service_input_dto import (
    QuestionAnswerReviewServiceInputDTO,
)
from apps.exercises.question_answer.dto.question_answer_review_service_output_dto import (
    QuestionAnswerReviewServiceOutputDTO,
)
from apps.exercises.question_answer.integrations.review_question_answer.dto.integration_review_question_answer_payload_dto import (
    IntegrationReviewQuestionAnswerPayloadDTO,
)
from apps.exercises.question_answer.integrations.review_question_answer.exceptions.integration_review_question_answer_exception import (
    IntegrationReviewQuestionAnswerException,
)
from apps.exercises.question_answer.integrations.review_question_answer.services.integration_review_question_answer_gemini_service import (
    IntegrationReviewQuestionAnswerGeminiService,
)
from apps.exercises.question_answer.model_choices.question_answer_task_type_choices import (
    QuestionAnswerTaskTypeChoices,
)
from apps.exercises.question_answer.models import (
    QuestionAnswerTaskModel,
    QuestionAnswerTaskLogModel,
)
from apps.finance.model_choices.balance_debit_transaction_operation_choices import (
    BalanceDebitTransactionOperationChoices,
)
from apps.finance.services.balance_debit_service import BalanceDebitService
from apps.report.dto.abuse_service_input_dto import AbuseServiceInputDTO
from apps.report.services.abuse_service import AbuseService

if TYPE_CHECKING:
    from apps.exercises.question_answer.integrations.review_question_answer.services.integration_review_question_answer_service import (
        IntegrationReviewQuestionAnswerService,
    )
    from apps.common.dto.integration_tokens_usage_result_dto import IntegrationTokensUsageResultDTO


class QuestionAnswerReviewService:
    _price = settings.PRICE_QUESTION_ANSWER

    _dto: QuestionAnswerReviewServiceInputDTO

    _task_model: QuestionAnswerTaskModel
    _profile_model: UserProfileModel

    _balance_debit_service: BalanceDebitService
    _integration_review_service: 'IntegrationReviewQuestionAnswerService' = (
        IntegrationReviewQuestionAnswerGeminiService
    )
    _accuracy_percentage_service = AccuracyPercentageService()
    _abuse_service = AbuseService

    _integration_service_error = MessageErrorAPIException(
        message=_(
            "We’re experiencing issues with the speech recognition service. Please try again later.",
        ),
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
    )
    _invalid_user_input_error = ServiceInvalidUserInputErrorAPIException(
        message=_(
            "We couldn't understand your message. "
            "Please speak or write more clearly and try again."
        ),
    )

    def __init__(self, input_dto: QuestionAnswerReviewServiceInputDTO):
        self._dto = input_dto
        self._profile_model = UserProfileModel.objects.get_by_user_with_languages(
            user=self._dto.user,
        )
        self._task_model = QuestionAnswerTaskModel.objects.get(
            id=self._dto.task_id,
        )
        self._balance_debit_service = BalanceDebitService(
            user=self._dto.user,
            operation=BalanceDebitTransactionOperationChoices.QUESTION_ANSWER_REVIEW,
        )

    def review(self) -> QuestionAnswerReviewServiceOutputDTO:
        try:
            self._balance_debit_service.hold(amount=self._price)

            integration_service = self._integration_review_service(
                self._get_integration_payload(),
            )

            review_result = integration_service.review()
            review_data = review_result.data

            self._balance_debit_service.commit()

            if not review_data.is_valid:
                raise self._invalid_user_input_error

            self._create_question_answer_log()

            self._run_celery_task_to_create_report(
                tokens_usage=review_result.tokens_usage,
            )

            return QuestionAnswerReviewServiceOutputDTO.from_integration_dto(
                integration_data=review_data,
                accuracy_percentage=self._accuracy_percentage_service.calculate(
                    user_transcribe=review_data.user_transcribe,
                    corrected_answer=review_data.corrected_answer,
                ),
            )

        except IntegrationSafetyException as exc:
            self._balance_debit_service.commit()

            self._create_abuse_report(exc)

            raise safety_message_error_api_exception

        except IntegrationReviewQuestionAnswerException:
            self._balance_debit_service.cancel()

            raise self._integration_service_error

    def _get_integration_payload(self):
        learning_language = self._profile_model.learning_language
        learning_language_payload = IntegrationLanguagePayloadDto(
            code=learning_language.code,
            name=learning_language.name_en,
        )

        ai_reply_language = self._profile_model.ai_reply_language
        ai_reply_language_payload = IntegrationLanguagePayloadDto(
            code=ai_reply_language.code,
            name=ai_reply_language.name_en,
        )

        return IntegrationReviewQuestionAnswerPayloadDTO(
            task_text=self._task_model.text,
            task_type=QuestionAnswerTaskTypeChoices(self._task_model.task_type),
            audio_file=self._dto.audio_file,
            language_level=self._profile_model.language_level,
            learning_language=learning_language_payload,
            ai_reply_language=ai_reply_language_payload,
        )

    def _create_question_answer_log(self):
        QuestionAnswerTaskLogModel.objects.create_or_update_date(
            user=self._dto.user,
            task=self._task_model,
        )

    def _run_celery_task_to_create_report(self, tokens_usage: 'IntegrationTokensUsageResultDTO'):
        run_celery_task(
            task=question_answer_review_create_report_celery_task,
            question_answer_id=self._task_model.id,
            task_type=QuestionAnswerTaskTypeChoices(self._task_model.task_type),
            user_id=self._dto.user.id,
            audio_duration=self._dto.audio_duration,
            token_count_audio=tokens_usage.audio,
            token_count_text=tokens_usage.text,
            token_count_output=tokens_usage.output,
            total_price=self._price,
        )

    def _create_abuse_report(self, exception: IntegrationSafetyException):
        self._abuse_service(
            AbuseServiceInputDTO(
                user=self._dto.user,
                request=self._dto.request,
                data=exception.data,
            ),
        ).create_report()
