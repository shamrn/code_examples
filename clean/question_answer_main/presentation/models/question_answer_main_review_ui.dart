import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/common/models/presentation/correction_ui.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_review_entity.dart';

part 'question_answer_main_review_ui.freezed.dart';

@freezed
abstract class QuestionAnswerMainReviewUi with _$QuestionAnswerMainReviewUi {
  const factory QuestionAnswerMainReviewUi({
    required String userTranscribe,
    required List<CorrectionUi> corrections,
    required int accuracyPercentage,
    required String? correctedAnswer,
    required String? naturalVersion,
  }) = _QuestionAnswerMainReviewUi;

  factory QuestionAnswerMainReviewUi.fromEntity(
    QuestionAnswerMainReviewEntity entity,
  ) => QuestionAnswerMainReviewUi(
    userTranscribe: entity.userTranscribe,
    corrections: entity.corrections.map(CorrectionUi.fromEntity).toList(),
    accuracyPercentage: entity.accuracyPercentage.toInt(),
    correctedAnswer: entity.correctedAnswer,
    naturalVersion: entity.naturalVersion,
  );
}
