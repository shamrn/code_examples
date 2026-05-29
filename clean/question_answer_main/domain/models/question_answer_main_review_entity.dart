import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/common/models/domain/correction_entity.dart';

part 'question_answer_main_review_entity.freezed.dart';

@freezed
abstract class QuestionAnswerMainReviewEntity
    with _$QuestionAnswerMainReviewEntity {
  const factory QuestionAnswerMainReviewEntity({
    required String userTranscribe,
    required List<CorrectionEntity> corrections,
    required double accuracyPercentage,
    required String? correctedAnswer,
    required String? naturalVersion,
  }) = _QuestionAnswerMainReviewEntity;
}
