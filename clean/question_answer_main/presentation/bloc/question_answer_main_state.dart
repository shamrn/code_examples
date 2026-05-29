import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/common/models/presentation/content_status.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_filter_options.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_review_ui.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_task_ui.dart';

part 'question_answer_main_state.freezed.dart';

@freezed
abstract class QuestionAnswerMainState with _$QuestionAnswerMainState {
  const factory QuestionAnswerMainState({
    @Default(ContentStatus.loading) ContentStatus contentStatus,
    @Default(false) bool isSoundRecording,
    @Default(false) bool isReviewLoading,
    @Default(false) bool isNextTaskAvailable,
    @Default(QuestionAnswerMainFilterOptions())
    QuestionAnswerMainFilterOptions filterOptions,
    QuestionAnswerMainTaskUi? task,
    QuestionAnswerMainReviewUi? review,
    String? audioPath,
  }) = _QuestionAnswerMainState;
}
