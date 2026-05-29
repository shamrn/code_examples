import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:smooth_corner/smooth_corner.dart';
import 'package:speak_ai/common/ui/app_assets.dart';
import 'package:speak_ai/common/ui/app_colors.dart';
import 'package:speak_ai/common/ui/app_sizes.dart';
import 'package:speak_ai/common/ui/app_text_styles.dart';
import 'package:speak_ai/features/common/extensions/bottom_sheet_extension.dart';
import 'package:speak_ai/features/common/extensions/localization_extension.dart';
import 'package:speak_ai/features/common/widgets/animations/active_visibility.dart';
import 'package:speak_ai/features/common/widgets/animations/scalable_tap.dart';
import 'package:speak_ai/features/common/widgets/audio/voice_recorder_bar.dart';
import 'package:speak_ai/features/common/widgets/boards/activity_board.dart';
import 'package:speak_ai/features/common/widgets/boxes/blurred_box.dart';
import 'package:speak_ai/features/common/widgets/boxes/information_box.dart';
import 'package:speak_ai/features/common/widgets/boxes/information_correction_box.dart';
import 'package:speak_ai/features/common/widgets/buttons/filter_option.dart';
import 'package:speak_ai/features/common/widgets/functions/context_menu_builder.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/results/question_answer_filter_language_level_page_results.dart';
import 'package:speak_ai/features/main/exercises/question_answer/common/results/question_answer_filter_task_type_page_results.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_filter_language_level/presentation/question_answer_filter_language_level_page.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_filter_task_type/presentation/question_answer_filter_task_type_page.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_cubit.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_state.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_review_ui.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/models/question_answer_main_task_ui.dart';

class QuestionAnswerMainContent extends StatelessWidget {
  const QuestionAnswerMainContent({
    required QuestionAnswerMainCubit bloc,
    super.key,
  }) : _bloc = bloc;

  final QuestionAnswerMainCubit _bloc;

  Future<void> _onFilterTaskTypeTap(BuildContext context) async {
    final QuestionAnswerFilterTaskTypePageResults? results = await context
        .showBottomSheet<QuestionAnswerFilterTaskTypePageResults?>(
          title: context.locale.questionAnswerMainFilterOptionTaskType,
          child: QuestionAnswerFilterTaskTypePage(
            arguments: _bloc.selectTaskTypeFilter(),
          ),
        );

    await _bloc.applyTaskTypeFilter(results);
  }

  Future<void> _onFilterLanguageLevelTap(BuildContext context) async {
    final QuestionAnswerFilterLanguageLevelPageResults? results = await context
        .showBottomSheet<QuestionAnswerFilterLanguageLevelPageResults?>(
          title: context.locale.questionAnswerMainFilterOptionLanguageLevel,
          child: QuestionAnswerFilterLanguageLevelPage(
            arguments: _bloc.selectLanguageLevelFilter(),
          ),
        );

    await _bloc.applyLanguageLevelFilter(results);
  }

  Future<void> _onNextTaskTap() async {
    await _bloc.loadNextTask();
  }

  void _onAudioChanged(String audioPath) {
    _bloc.setAudioPath(audioPath);
  }

  void _onRecord(bool value) {
    _bloc.setRecording(value);
  }

  void _onReviewTap() {
    _bloc.submitReview();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: .only(top: 8.h),
          child: Column(
            spacing: 16.h,
            children: [
              _FiltersBar(
                onTaskTypeTap: () => _onFilterTaskTypeTap(context),
                onLanguageLevelTap: () => _onFilterLanguageLevelTap(context),
              ),
              _TaskCard(onNextTaskTap: _onNextTaskTap),
              const Expanded(child: _ReviewBoard()),
            ],
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: BlurredBox(
            child: _RecorderBarPanel(
              onAudioChanged: _onAudioChanged,
              onRecord: _onRecord,
              onTapSubmit: _onReviewTap,
            ),
          ),
        ),
      ],
    );
  }
}

class _FiltersBar extends StatelessWidget {
  const _FiltersBar({
    required VoidCallback onTaskTypeTap,
    required VoidCallback onLanguageLevelTap,
  }) : _onTaskTypeTap = onTaskTypeTap,
       _onLanguageLevelTap = onLanguageLevelTap;

  final VoidCallback _onTaskTypeTap;
  final VoidCallback _onLanguageLevelTap;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      QuestionAnswerMainCubit,
      QuestionAnswerMainState,
      ({bool isTaskTypeSelected, bool isLanguageLevelSelected})
    >(
      selector: (state) => (
        isTaskTypeSelected: state.filterOptions.taskTypes.isNotEmpty,
        isLanguageLevelSelected: state.filterOptions.languageLevels.isNotEmpty,
      ),
      builder: (_, state) => Align(
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          scrollDirection: .horizontal,
          padding: .symmetric(horizontal: AppSizes.baseHorizontalPadding),
          child: Row(
            spacing: 12.w,
            children: [
              FilterOption(
                title: context.locale.questionAnswerMainFilterOptionTaskType,
                isSelected: state.isTaskTypeSelected,
                unselectedColor: AppColors.backgroundSecond,
                onTap: _onTaskTypeTap,
              ),
              FilterOption(
                title:
                    context.locale.questionAnswerMainFilterOptionLanguageLevel,
                isSelected: state.isLanguageLevelSelected,
                unselectedColor: AppColors.backgroundSecond,
                onTap: _onLanguageLevelTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required VoidCallback onNextTaskTap})
    : _onNextTaskTap = onNextTaskTap;

  final VoidCallback _onNextTaskTap;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      QuestionAnswerMainCubit,
      QuestionAnswerMainState,
      ({QuestionAnswerMainTaskUi? task, bool isNextTaskAvailable})
    >(
      selector: (state) =>
          (task: state.task, isNextTaskAvailable: state.isNextTaskAvailable),
      builder: (_, state) => state.task == null
          ? const SizedBox.shrink()
          : Padding(
              padding: .symmetric(horizontal: AppSizes.baseHorizontalPadding),
              child: SizedBox(
                width: MediaQuery.widthOf(context),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: SmoothRectangleBorder(
                      smoothness: 1.0,
                      borderRadius: .only(
                        topLeft: .circular(20.r),
                        topRight: .circular(20.r),
                        bottomLeft: .circular(20.r),
                      ),
                    ),
                    color: AppColors.backgroundSecond,
                  ),
                  child: Padding(
                    padding: .all(16.r),
                    child: Stack(
                      fit: .passthrough,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: ActiveVisibility(
                            isActive: state.isNextTaskAvailable,
                            child: ScalableTap(
                              onTap: _onNextTaskTap,
                              child: SizedBox(
                                width: 44.w,
                                height: 44.w,
                                child: DecoratedBox(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.backgroundFirst,
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      AppAssets.refreshIcon,
                                      width: 24.w,
                                      height: 24.w,
                                      colorFilter: const ColorFilter.mode(
                                        AppColors.primary,
                                        .srcIn,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          child: SelectableText(
                            state.task!.taskType.getHintText(context),
                            style: AppTextStyles.notoSansDspMedium.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.textFourth,
                            ),
                            contextMenuBuilder:
                                buildContextMenuWithLearningActions,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: .only(right: 48.w, bottom: 24.h),
                            child: SelectableText(
                              state.task!.text,
                              style: AppTextStyles.notoSansDspMedium.copyWith(
                                fontSize: 18.sp,
                              ),
                              contextMenuBuilder:
                                  buildContextMenuWithLearningActions,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _ReviewBoard extends StatelessWidget {
  const _ReviewBoard();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      QuestionAnswerMainCubit,
      QuestionAnswerMainState,
      ({QuestionAnswerMainTaskUi? task, QuestionAnswerMainReviewUi? review})
    >(
      selector: (state) => (task: state.task, review: state.review),
      builder: (_, state) => ActivityBoard(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.chatGradientFirst,
            AppColors.chatGradientSecond,
            AppColors.chatGradientThird,
          ],
          stops: [0, 0.45, 1.0],
        ),
        child: SingleChildScrollView(
          padding: .only(
            top: 16.h,
            bottom:
                MediaQuery.paddingOf(context).bottom +
                AppSizes.voiceRecorderBarHeight +
                16.h,
            left: AppSizes.baseHorizontalPadding,
            right: AppSizes.baseHorizontalPadding,
          ),
          child: Column(
            spacing: 16.h,
            children: [
              InformationCorrectionBox(
                title:
                    state.task?.taskType.getSectionTranscribeTitle(context) ??
                    '',
                iconAsset: AppAssets.exerciseUserTranscribeVersionIcon,
                isActive: state.review != null,
                userTranscribe: state.review?.userTranscribe,
                corrections: state.review?.corrections,
                bottomChild: Align(
                  alignment: Alignment.bottomLeft,
                  child: state.review == null
                      ? const SizedBox()
                      : Text(
                          context.locale.describeImageSectionAccuracyScoreValue(
                            state.review!.accuracyPercentage,
                          ),
                          style: AppTextStyles.notoSansDspMedium.copyWith(
                            fontSize: 16.sp,
                            color: AppColors.textFourth,
                          ),
                        ),
                ),
              ),
              InformationBox(
                title:
                    context.locale.questionAnswerSectionCorrectedVersionTitle,
                iconAsset: AppAssets.exerciseUserCorrectedVersionIcon,
                isActive: state.review?.correctedAnswer != null,
                child: SelectableText(
                  state.review?.correctedAnswer ?? '',
                  style: AppTextStyles.notoSansDspRegular,
                  contextMenuBuilder: buildContextMenuWithLearningActions,
                ),
              ),
              InformationBox(
                title: context.locale.questionAnswerSectionNaturalVersionTitle,
                iconAsset: AppAssets.exerciseUserNaturalVersionIcon,
                isActive: state.review?.naturalVersion != null,
                child: SelectableText(
                  state.review?.naturalVersion ?? '',
                  style: AppTextStyles.notoSansDspRegular,
                  contextMenuBuilder: buildContextMenuWithLearningActions,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecorderBarPanel extends StatelessWidget {
  const _RecorderBarPanel({
    required ValueChanged<String> onAudioChanged,
    required ValueChanged<bool> onRecord,
    required VoidCallback onTapSubmit,
  }) : _onAudioChanged = onAudioChanged,
       _onRecord = onRecord,
       _onTapSubmit = onTapSubmit;

  final ValueChanged<String> _onAudioChanged;
  final ValueChanged<bool> _onRecord;
  final VoidCallback _onTapSubmit;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      QuestionAnswerMainCubit,
      QuestionAnswerMainState,
      ({bool isSoundRecording, bool isReviewLoading, String? audioPath})
    >(
      selector: (state) => (
        isSoundRecording: state.isSoundRecording,
        isReviewLoading: state.isReviewLoading,
        audioPath: state.audioPath,
      ),
      builder: (_, state) => VoiceRecorderBar(
        isSoundRecording: state.isSoundRecording,
        isSubmitLoading: state.isReviewLoading,
        audioPath: state.audioPath,
        onAudioChanged: _onAudioChanged,
        onRecord: _onRecord,
        onTapSubmit: _onTapSubmit,
      ),
    );
  }
}
