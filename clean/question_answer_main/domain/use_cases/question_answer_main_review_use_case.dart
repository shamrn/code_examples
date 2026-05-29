import 'package:injectable/injectable.dart';
import 'package:speak_ai/features/common/models/domain/result.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_review_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/repositories/question_answer_main_review_repository.dart';

@injectable
class QuestionAnswerMainReviewUseCase {
  const QuestionAnswerMainReviewUseCase({
    required QuestionAnswerMainReviewRepository reviewRepository,
  }) : _reviewRepository = reviewRepository;

  final QuestionAnswerMainReviewRepository _reviewRepository;

  Future<Result<QuestionAnswerMainErrors, QuestionAnswerMainReviewEntity>>
  review({required int taskId, required String audioPath}) =>
      _reviewRepository.review(taskId: taskId, audioPath: audioPath);
}
