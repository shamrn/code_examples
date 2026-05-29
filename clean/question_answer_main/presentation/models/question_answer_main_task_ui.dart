import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/models/question_answer_task_type.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_task_entity.dart';

part 'question_answer_main_task_ui.freezed.dart';

@freezed
abstract class QuestionAnswerMainTaskUi with _$QuestionAnswerMainTaskUi {
  const factory QuestionAnswerMainTaskUi({
    required int id,
    required String text,
    required QuestionAnswerTaskType taskType,
  }) = _QuestionAnswerMainTaskUi;

  factory QuestionAnswerMainTaskUi.fromEntity(
    QuestionAnswerMainTaskEntity entity,
  ) => QuestionAnswerMainTaskUi(
    id: entity.id,
    text: entity.text,
    taskType: entity.taskType,
  );
}
