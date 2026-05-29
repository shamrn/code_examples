import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/models/question_answer_task_type.dart';

part 'question_answer_main_task_entity.freezed.dart';

@freezed
abstract class QuestionAnswerMainTaskEntity
    with _$QuestionAnswerMainTaskEntity {
  const factory QuestionAnswerMainTaskEntity({
    required int id,
    required String text,
    required QuestionAnswerTaskType taskType,
  }) = _QuestionAnswerMainTaskEntity;
}
