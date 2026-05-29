import 'package:speak_ai/features/common/models/domain/correction_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/data/models/question_answer_main_review_response.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_review_entity.dart';

extension QuestionAnswerMainReviewResponseMapper
    on QuestionAnswerMainReviewResponse {
  QuestionAnswerMainReviewEntity toEntity() => QuestionAnswerMainReviewEntity(
    userTranscribe: userTranscribe,
    accuracyPercentage: accuracyPercentage,
    correctedAnswer: correctedAnswer,
    naturalVersion: naturalVersion,
    corrections: corrections
        .map(
          (correction) => CorrectionEntity(
            original: correction.original,
            corrected: correction.corrected,
            reason: correction.reason,
          ),
        )
        .toList(),
  );
}
