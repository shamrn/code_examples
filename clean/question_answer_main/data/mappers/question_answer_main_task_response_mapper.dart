import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/models/question_answer_main_task_response.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_task_entity.dart';

extension QuestionAnswerMainTaskResponseMapper
    on QuestionAnswerMainTaskResponse {
  QuestionAnswerMainTaskEntity toEntity() =>
      QuestionAnswerMainTaskEntity(id: id, text: text, taskType: taskType);
}
