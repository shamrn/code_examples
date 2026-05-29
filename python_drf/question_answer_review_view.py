from rest_framework import status
from rest_framework.views import APIView, Response

from apps.common.view_permissions.has_positive_balance_permission import (
    HasPositiveBalancePermission,
)
from apps.exercises.question_answer.dto.question_answer_review_service_input_dto import (
    QuestionAnswerReviewServiceInputDTO,
)
from apps.exercises.question_answer.serializers.question_answer_review_request_serializer import (
    QuestionAnswerReviewRequestSerializer,
)
from apps.exercises.question_answer.serializers.question_answer_review_response_serializer import (
    QuestionAnswerReviewResponseSerializer,
)
from apps.exercises.question_answer.services.question_answer_review_service import (
    QuestionAnswerReviewService,
)


class QuestionAnswerReviewView(APIView):
    permission_classes = (HasPositiveBalancePermission,)

    _request_serializer_class = QuestionAnswerReviewRequestSerializer
    _response_serializer_class = QuestionAnswerReviewResponseSerializer

    _service_class = QuestionAnswerReviewService

    def post(self, request):
        serializer = self._request_serializer_class(data=request.data)
        serializer.is_valid(raise_exception=True)

        service_input_dto = QuestionAnswerReviewServiceInputDTO.from_request(
            request=request,
            user=request.user,
            serializer=serializer,
        )

        service_class = self._service_class(service_input_dto)

        service_output_dto = service_class.review()

        response_serializer = self._response_serializer_class(instance=service_output_dto)

        return Response(data=response_serializer.data, status=status.HTTP_200_OK)
