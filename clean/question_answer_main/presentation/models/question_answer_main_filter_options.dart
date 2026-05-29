import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/common/models/presentation/language_level_item_ui.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/models/question_answer_task_type.dart';

part 'question_answer_main_filter_options.freezed.dart';

@freezed
abstract class QuestionAnswerMainFilterOptions
    with _$QuestionAnswerMainFilterOptions {
  const factory QuestionAnswerMainFilterOptions({
    @Default(QuestionAnswerTaskType.values)
    List<QuestionAnswerTaskType> taskTypes,
    @Default([]) List<LanguageLevelItemUi> languageLevels,
  }) = _QuestionAnswerMainFilterOptions;
}
