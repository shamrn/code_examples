import 'package:speak_ai/features/common/models/domain/result.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_review_entity.dart';

abstract interface class QuestionAnswerMainReviewRepository {
  Future<Result<QuestionAnswerMainErrors, QuestionAnswerMainReviewEntity>>
  review({required int taskId, required String audioPath});
}
