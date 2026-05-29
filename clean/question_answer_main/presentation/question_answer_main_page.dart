import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speak_ai/common/bloc/state_with_bloc_and_effects.dart';
import 'package:speak_ai/features/common/extensions/bottom_flash_bar_extension.dart';
import 'package:speak_ai/features/common/extensions/localization_extension.dart';
import 'package:speak_ai/features/common/models/presentation/content_status.dart';
import 'package:speak_ai/features/common/widgets/animations/animated_content.dart';
import 'package:speak_ai/features/common/widgets/bars/app_top_bar.dart';
import 'package:speak_ai/features/common/widgets/placeholders/error_placeholder.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_cubit.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_effect.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/bloc/question_answer_main_state.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/widgets/question_answer_main_content.dart';
import 'package:speak_ai/features/main/exercises/question_answer/question_answer_main/presentation/widgets/question_answer_main_loading.dart';

@RoutePage()
class QuestionAnswerMainPage extends StatefulWidget {
  const QuestionAnswerMainPage({super.key});

  @override
  State<QuestionAnswerMainPage> createState() => _QuestionAnswerMainPageState();
}

class _QuestionAnswerMainPageState
    extends
        StateWithBlocAndEffects<
          QuestionAnswerMainCubit,
          QuestionAnswerMainState,
          QuestionAnswerMainEffect,
          QuestionAnswerMainPage
        > {
  @override
  void onEffect(BuildContext context, QuestionAnswerMainEffect effect) =>
      switch (effect) {
        UnknownError() => context.bottomFlashBars.showUnknownError(),
        ServerError(message: final message) =>
          context.bottomFlashBars.showServerError(message),
        BalanceEmptyInfo(message: final message) =>
          context.bottomFlashBars.showBalanceEmptyInfo(description: message),
      };

  void _onRetryTap() {
    bloc.reloadTask();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        appBar: AppTopBar(title: context.locale.questionAnswerMainTopBarTitle),
        body:
            BlocSelector<
              QuestionAnswerMainCubit,
              QuestionAnswerMainState,
              ContentStatus
            >(
              selector: (state) => state.contentStatus,
              builder: (_, contentStatus) => AnimatedContent(
                contentStatus: contentStatus,
                loading: const QuestionAnswerMainLoading(),
                error: ErrorPlaceholder(onTapRetry: _onRetryTap),
                content: QuestionAnswerMainContent(bloc: bloc),
              ),
            ),
      ),
    );
  }
}
