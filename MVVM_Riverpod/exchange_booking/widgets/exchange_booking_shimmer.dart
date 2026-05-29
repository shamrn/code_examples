import 'package:arttek_mobile/features/common/widgets/field_box_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExchangeBookingShimmer extends StatelessWidget {
  const ExchangeBookingShimmer({super.key});

  static const int _fieldsCount = 5;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        _fieldsCount,
        (_) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: const FieldBoxShimmer(),
        ),
      ),
    );
  }
}
