import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/models/question_answer_task_type.dart';

part 'question_answer_main_filter_entity.freezed.dart';

@freezed
abstract class QuestionAnswerMainFilterEntity
    with _$QuestionAnswerMainFilterEntity {
  const factory QuestionAnswerMainFilterEntity({
    @Default([]) List<QuestionAnswerTaskType> taskTypes,
    @Default([]) List<String> languageLevelValues,
  }) = _QuestionAnswerMainFilterEntity;
}
