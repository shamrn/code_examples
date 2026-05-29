import 'package:arttek_mobile/common/providers/utils/auto_dispose_consumer_state_with_provider.dart';
import 'package:arttek_mobile/common/routing/app_router.gr.dart';
import 'package:arttek_mobile/common/ui/app_colors.dart';
import 'package:arttek_mobile/common/ui/app_text_styles.dart';
import 'package:arttek_mobile/features/common/extensions/bottom_flash_bar_extension.dart';
import 'package:arttek_mobile/features/common/extensions/localization_extension.dart';
import 'package:arttek_mobile/features/common/models/item_ui.dart';
import 'package:arttek_mobile/features/common/widgets/animated_fade.dart';
import 'package:arttek_mobile/features/common/widgets/app_top_bar.dart';
import 'package:arttek_mobile/features/common/widgets/field_box_shimmer.dart';
import 'package:arttek_mobile/features/common/widgets/keyboard_safe_intrinsic_scroll_view.dart';
import 'package:arttek_mobile/features/common/widgets/outline_solid_button.dart';
import 'package:arttek_mobile/features/common/widgets/single_searchable_dropdown_field.dart';
import 'package:arttek_mobile/features/main/exchange/common/arguments/exchange_booking_arguments.dart';
import 'package:arttek_mobile/features/main/exchange/exchange_booking/provider/exchange_booking_provider.dart';
import 'package:arttek_mobile/features/main/exchange/exchange_booking/provider/exchange_booking_state.dart';
import 'package:arttek_mobile/features/main/exchange/exchange_booking/widgets/exchange_booking_shimmer.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class ExchangeBookingPage extends ConsumerStatefulWidget {
  const ExchangeBookingPage({
    required ExchangeBookingArguments arguments,
    super.key,
  }) : _arguments = arguments;

  final ExchangeBookingArguments _arguments;

  @override
  ConsumerState<ExchangeBookingPage> createState() =>
      // ignore: no_logic_in_create_state
      _ExchangeBookingPageState(_arguments);
}

class _ExchangeBookingPageState extends AutoDisposeConsumerStateWithProvider<
    ExchangeBookingProvider, ExchangeBookingState, ExchangeBookingPage> {
  _ExchangeBookingPageState(ExchangeBookingArguments arguments)
      : super(param1: arguments);

  void _errorsListener(
    ExchangeBookingState? previous,
    ExchangeBookingState next,
  ) {
    final errors = next.errors;
    if (errors == null) return;

    if (errors.isUnknownError) context.bottomFlashBars.showUnknownError();
    if (errors.isServerError) context.bottomFlashBars.showServerError();

    if (errors.isQuoteIncorrect) {
      context.bottomFlashBars.showInformation(
        title: context.locale.quoteIncorrectBarTitle,
        description: context.locale.quoteIncorrectBarDescription,
      );
    }

    ref.read(provider.notifier).resetErrors();
  }

  void _onContractorChanged(ItemUi? contractor) {
    ref.read(provider.notifier).updateContractor(contractor);
  }

  void _onContractorCleared() {
    ref.read(provider.notifier).clearContractor();
  }

  void _onDriverChanged(ItemUi? driver) {
    ref.read(provider.notifier).updateDriver(driver);
  }

  void _onDriverCleared() {
    ref.read(provider.notifier).clearDriver();
  }

  void _onVehicleChanged(ItemUi? vehicle) {
    ref.read(provider.notifier).updateVehicle(vehicle);
  }

  void _onVehicleCleared() {
    ref.read(provider.notifier).clearVehicle();
  }

  void _onTrailerChanged(ItemUi? trailer) {
    ref.read(provider.notifier).updateTrailer(trailer);
  }

  void _onTrailerCleared() {
    ref.read(provider.notifier).clearTrailer();
  }

  void _onContractChanged(ItemUi? contract) {
    ref.read(provider.notifier).updateContract(contract);
  }

  void _onContractCleared() {
    ref.read(provider.notifier).clearContract();
  }

  void _onTapContinue() {
    final confirmationArguments =
        ref.read(provider.notifier).getExchangeBookingConfirmationArguments();

    context.router.push(
      ExchangeBookingConfirmationRoute(arguments: confirmationArguments),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(provider, _errorsListener);

    final state = ref.watch(provider);

    return Scaffold(
      appBar: AppTopBar(title: context.locale.exchangeBookingTopBarTitle),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            top: 20.h,
            left: 15.w,
            right: 15.w,
          ),
          child: KeyboardSafeIntrinsicScrollView(
            child: AnimatedFade(
              fadeState: state.isLoading
                  ? AnimatedFadeState.showFirst
                  : AnimatedFadeState.showSecond,
              firstChild: const ExchangeBookingShimmer(),
              secondChild: Column(
                children: [
                  SingleSearchableDropdownField<ItemUi>(
                    title: context.locale.exchangeBookingContractorFieldTitle,
                    hintText: context.locale.optionFieldHint,
                    items: state.optionsData.contractors,
                    value: state.optionsData.contractor,
                    onChanged: _onContractorChanged,
                    onClear: _onContractorCleared,
                  ),
                  SizedBox(height: 12.h),
                  AnimatedFade(
                    fadeState: state.isOptionsByContractorLoading
                        ? AnimatedFadeState.showFirst
                        : AnimatedFadeState.showSecond,
                    firstChild: const FieldBoxShimmer(),
                    secondChild: SingleSearchableDropdownField<ItemUi>(
                      title: context.locale.exchangeBookingDriverFieldTitle,
                      hintText: context.locale.optionFieldHint,
                      items: state.optionsData.drivers,
                      value: state.optionsData.driver,
                      onChanged: _onDriverChanged,
                      onClear: _onDriverCleared,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  AnimatedFade(
                    fadeState: state.isOptionsByContractorLoading
                        ? AnimatedFadeState.showFirst
                        : AnimatedFadeState.showSecond,
                    firstChild: const FieldBoxShimmer(),
                    secondChild: SingleSearchableDropdownField<ItemUi>(
                      title: context.locale.exchangeBookingVehicleFieldTitle,
                      hintText: context.locale.optionFieldHint,
                      items: state.optionsData.vehicles,
                      value: state.optionsData.vehicle,
                      onChanged: _onVehicleChanged,
                      onClear: _onVehicleCleared,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  AnimatedFade(
                    fadeState: state.isOptionsByContractorLoading
                        ? AnimatedFadeState.showFirst
                        : AnimatedFadeState.showSecond,
                    firstChild: const FieldBoxShimmer(),
                    secondChild: SingleSearchableDropdownField<ItemUi>(
                      title: context.locale.exchangeBookingTrailerFieldTitle,
                      hintText: context.locale.optionFieldHint,
                      items: state.optionsData.trailers,
                      value: state.optionsData.trailer,
                      onChanged: _onTrailerChanged,
                      onClear: _onTrailerCleared,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  AnimatedFade(
                    fadeState: state.isOptionsByContractorLoading
                        ? AnimatedFadeState.showFirst
                        : AnimatedFadeState.showSecond,
                    firstChild: const FieldBoxShimmer(),
                    secondChild: SingleSearchableDropdownField<ItemUi>(
                      title: context.locale.exchangeBookingContractFieldTitle,
                      hintText: context.locale.optionFieldHint,
                      items: state.optionsData.contracts,
                      value: state.optionsData.contract,
                      onChanged: _onContractChanged,
                      onClear: _onContractCleared,
                    ),
                  ),
                  const Spacer(),
                  OutlineSolidButton(
                    onTap: _onTapContinue,
                    title: context.locale.exchangeBookingContinueButtonLabel,
                    isEnabled: state.isContinueButtonEnabled,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    context.locale.exchangeBookingInformation(
                      state.userPhone ?? context.locale.dashSymbol,
                    ),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.interRegular.copyWith(
                      fontSize: 14.sp,
                      color: AppColors.textSecond,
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
