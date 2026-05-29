import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_answer_main_effect.freezed.dart';

@freezed
sealed class QuestionAnswerMainEffect with _$QuestionAnswerMainEffect {
  const factory QuestionAnswerMainEffect.unknownError() = UnknownError;

  const factory QuestionAnswerMainEffect.serverError(String? message) =
      ServerError;

  const factory QuestionAnswerMainEffect.balanceEmptyInfo(String? message) =
      BalanceEmptyInfo;
}
