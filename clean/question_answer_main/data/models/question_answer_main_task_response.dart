import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/models/question_answer_task_type.dart';

part 'question_answer_main_task_response.freezed.dart';
part 'question_answer_main_task_response.g.dart';

@freezed
abstract class QuestionAnswerMainTaskResponse
    with _$QuestionAnswerMainTaskResponse {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory QuestionAnswerMainTaskResponse({
    required int id,
    required String text,
    required QuestionAnswerTaskType taskType,
  }) = _QuestionAnswerMainTaskResponse;

  factory QuestionAnswerMainTaskResponse.fromJson(Map<String, dynamic> json) =>
      _$QuestionAnswerMainTaskResponseFromJson(json);
}
