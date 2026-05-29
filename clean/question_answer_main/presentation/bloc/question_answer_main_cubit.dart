import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:speak_ai/common/bloc/base_cubit_with_effects.dart';
import 'package:speak_ai/common/services/rate_app/presentation/coordinators/rate_app_prompt_coordinator.dart';
import 'package:speak_ai/features/common/models/domain/base_errors.dart';
import 'package:speak_ai/features/common/models/domain/language_level_options_entity.dart';
import 'package:speak_ai/features/common/models/presentation/content_status.dart';
import 'package:speak_ai/features/common/models/presentation/language_level_item_ui.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/arguments/question_answer_filter_language_level_page_arguments.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/arguments/question_answer_filter_task_type_page_arguments.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/domain/use_cases/question_answer_language_level_options_use_case.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/results/question_answer_filter_language_level_page_results.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/results/question_answer_filter_task_type_page_results.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/coordinators/question_answer_main_task_coordinator.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_errors.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_filter_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_review_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/models/question_answer_main_task_entity.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/domain/use_cases/question_answer_main_review_use_case.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_effect.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_state.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_review_ui.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_task_ui.dart';

@injectable
class QuestionAnswerMainCubit
    extends
        BaseCubitWithEffects<
          QuestionAnswerMainState,
          QuestionAnswerMainEffect
        > {
  QuestionAnswerMainCubit({
    required RateAppPromptCoordinator rateAppPromptCoordinator,
    required QuestionAnswerMainTaskCoordinator taskCoordinator,
    required QuestionAnswerLanguageLevelOptionsUseCase
    languageLevelOptionsUseCase,
    required QuestionAnswerMainReviewUseCase reviewUseCase,
  }) : _rateAppPromptCoordinator = rateAppPromptCoordinator,
       _taskCoordinator = taskCoordinator,
       _languageLevelOptionsUseCase = languageLevelOptionsUseCase,
       _reviewUseCase = reviewUseCase,

       super(const QuestionAnswerMainState());

  final RateAppPromptCoordinator _rateAppPromptCoordinator;
  final QuestionAnswerMainTaskCoordinator _taskCoordinator;
  final QuestionAnswerLanguageLevelOptionsUseCase _languageLevelOptionsUseCase;
  final QuestionAnswerMainReviewUseCase _reviewUseCase;

  @override
  Future<void> onInit() async {
    final errorsOrLanguageLevelOptions = await _languageLevelOptionsUseCase
        .getOptions();

    errorsOrLanguageLevelOptions.fold(
      _onGetLanguageLevelOptionsErrors,
      _onGetLanguageLevelsOptions,
    );

    if (errorsOrLanguageLevelOptions.isError) return;

    await _loadTask(isPageLoading: true);
  }

  @override
  Future<void> close() {
    _taskCoordinator.dispose();

    return super.close();
  }

  void _onGetLanguageLevelOptionsErrors(BaseErrors errors) {
    _emitErrorsEffects(
      errors.isServerError
          ? QuestionAnswerMainErrors.server(message: errors.serverMessage)
          : const QuestionAnswerMainErrors.unknown(),
    );

    safeEmit(state.copyWith(contentStatus: ContentStatus.error));
  }

  void _onGetLanguageLevelsOptions(LanguageLevelOptionsEntity entity) {
    final updatedFilterOptions = state.filterOptions.copyWith(
      languageLevels: [
        LanguageLevelItemUi.fromEntity(entity.defaultLanguageLevel),
      ],
    );

    safeEmit(state.copyWith(filterOptions: updatedFilterOptions));
  }

  QuestionAnswerFilterTaskTypePageArguments getFilterTaskTypePageArguments() =>
      QuestionAnswerFilterTaskTypePageArguments(
        selectedTaskTypes: state.filterOptions.taskTypes,
      );

  QuestionAnswerFilterLanguageLevelPageArguments
  getFilterLanguageLevelPageArguments() =>
      QuestionAnswerFilterLanguageLevelPageArguments(
        selectedLanguageLevels: state.filterOptions.languageLevels,
      );

  QuestionAnswerFilterTaskTypePageArguments selectTaskTypeFilter() =>
      getFilterTaskTypePageArguments();

  QuestionAnswerFilterLanguageLevelPageArguments selectLanguageLevelFilter() =>
      getFilterLanguageLevelPageArguments();

  Future<void> applyTaskTypeFilter(
    QuestionAnswerFilterTaskTypePageResults? result,
  ) async {
    if (result == null) return;

    final updatedFilterOptions = state.filterOptions.copyWith(
      taskTypes: result.selectedTaskTypes,
    );

    if (updatedFilterOptions == state.filterOptions) return;

    safeEmit(state.copyWith(filterOptions: updatedFilterOptions));

    await _loadTask(isPageLoading: true);
  }

  Future<void> applyLanguageLevelFilter(
    QuestionAnswerFilterLanguageLevelPageResults? result,
  ) async {
    if (result == null) return;

    final updatedFilterOptions = state.filterOptions.copyWith(
      languageLevels: result.selectedLanguageLevels,
    );

    if (updatedFilterOptions == state.filterOptions) return;

    safeEmit(state.copyWith(filterOptions: updatedFilterOptions));

    await _loadTask(isPageLoading: true);
  }

  Future<void> loadNextTask() async => _loadTask();

  Future<void> reloadTask() async => _loadTask(isPageLoading: true);

  Future<void> _loadTask({bool isPageLoading = false}) async {
    safeEmit(
      state.copyWith(
        contentStatus: isPageLoading
            ? ContentStatus.loading
            : ContentStatus.content,
        isNextTaskAvailable: false,
      ),
    );

    final errorsOrTask = await _taskCoordinator.getTask(_buildFilter());

    errorsOrTask.fold(_onGetTaskErrors, _onGetTask);
  }

  void _onGetTaskErrors(QuestionAnswerMainErrors errors) {
    _emitErrorsEffects(errors);

    safeEmit(
      state.copyWith(
        contentStatus: state.task == null
            ? ContentStatus.error
            : ContentStatus.content,
        isNextTaskAvailable: state.task != null,
      ),
    );
  }

  void _onGetTask(QuestionAnswerMainTaskEntity? entity) {
    safeEmit(
      state.copyWith(
        contentStatus: ContentStatus.content,
        isNextTaskAvailable: true,
        review: null,
        task: entity == null
            ? null
            : QuestionAnswerMainTaskUi.fromEntity(entity),
      ),
    );
  }

  QuestionAnswerMainFilterEntity _buildFilter() {
    final options = state.filterOptions;

    return QuestionAnswerMainFilterEntity(
      taskTypes: options.taskTypes,
      languageLevelValues: options.languageLevels
          .map((level) => level.value)
          .toList(),
    );
  }

  void setAudioPath(String audioPath) {
    safeEmit(state.copyWith(audioPath: audioPath));
  }

  void setRecording(bool value) {
    safeEmit(state.copyWith(isSoundRecording: value));
  }

  Future<void> submitReview() async {
    if (state.task == null || state.audioPath == null) return;

    safeEmit(state.copyWith(isReviewLoading: true));

    final errorsOrReview = await _reviewUseCase.review(
      taskId: state.task!.id,
      audioPath: state.audioPath!,
    );

    errorsOrReview.fold(_onReviewErrors, _onReview);
  }

  void _onReviewErrors(QuestionAnswerMainErrors errors) {
    _emitErrorsEffects(errors);

    safeEmit(state.copyWith(isReviewLoading: false));
  }

  void _onReview(QuestionAnswerMainReviewEntity entity) {
    safeEmit(
      state.copyWith(
        isReviewLoading: false,
        review: QuestionAnswerMainReviewUi.fromEntity(entity),
      ),
    );

    unawaited(_rateAppPromptCoordinator.onSuccessfulAiResponseReceived());
  }

  void _emitErrorsEffects(QuestionAnswerMainErrors errors) {
    emitEffect(switch (errors) {
      QuestionAnswerMainUnknownError() =>
        const QuestionAnswerMainEffect.unknownError(),

      QuestionAnswerMainServerError(:final message) =>
        QuestionAnswerMainEffect.serverError(message),

      QuestionAnswerMainBalanceEmptyError(:final message) =>
        QuestionAnswerMainEffect.balanceEmptyInfo(message),
    });
  }
}
