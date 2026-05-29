import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_answer_main_mark_viewed_request.freezed.dart';
part 'question_answer_main_mark_viewed_request.g.dart';

@freezed
abstract class QuestionAnswerMainMarkViewedRequest
    with _$QuestionAnswerMainMarkViewedRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory QuestionAnswerMainMarkViewedRequest({
    required List<int> taskIds,
  }) = _QuestionAnswerMainMarkViewed;

  factory QuestionAnswerMainMarkViewedRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$QuestionAnswerMainMarkViewedRequestFromJson(json);
}
