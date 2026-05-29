import 'package:speak_ai/features/common/models/domain/result.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_filter_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_task_entity.dart';

abstract interface class QuestionAnswerMainTaskRepository {
  Future<Result<QuestionAnswerMainErrors, List<QuestionAnswerMainTaskEntity>>>
  getTasks(QuestionAnswerMainFilterEntity filter);

  Future<void> markViewed(List<int> taskIds);
}
