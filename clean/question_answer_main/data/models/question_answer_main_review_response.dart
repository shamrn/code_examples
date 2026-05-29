import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/common/models/data/correction_response.dart';

part 'question_answer_main_review_response.freezed.dart';
part 'question_answer_main_review_response.g.dart';

@freezed
abstract class QuestionAnswerMainReviewResponse
    with _$QuestionAnswerMainReviewResponse {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory QuestionAnswerMainReviewResponse({
    required String userTranscribe,
    required List<CorrectionResponse> corrections,
    required double accuracyPercentage,
    required String? correctedAnswer,
    required String? naturalVersion,
  }) = _QuestionAnswerMainReviewResponse;

  factory QuestionAnswerMainReviewResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$QuestionAnswerMainReviewResponseFromJson(json);
}
