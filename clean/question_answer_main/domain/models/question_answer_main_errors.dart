import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_answer_main_errors.freezed.dart';

@freezed
sealed class QuestionAnswerMainErrors with _$QuestionAnswerMainErrors {
  const factory QuestionAnswerMainErrors.unknown() =
      QuestionAnswerMainUnknownError;

  const factory QuestionAnswerMainErrors.server({String? message}) =
      QuestionAnswerMainServerError;

  const factory QuestionAnswerMainErrors.balanceEmpty({String? message}) =
      QuestionAnswerMainBalanceEmptyError;
}
