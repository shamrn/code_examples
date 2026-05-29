import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:speak_ai/common/ui/app_sizes.dart';
import 'package:speak_ai/features/common/widgets/shimmers/container_shimmer.dart';
import 'package:speak_ai/features/common/widgets/shimmers/voice_recorder_bar_shimmer.dart';

class QuestionAnswerMainLoading extends StatelessWidget {
  const QuestionAnswerMainLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(top: 8.h),
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              children: [
                Padding(
                  padding: .symmetric(
                    horizontal: AppSizes.baseHorizontalPadding,
                  ),
                  child: Row(
                    spacing: 12.w,
                    children: [
                      ContainerShimmer(
                        width: 115.w,
                        height: 39.h,
                        borderRadius: .circular(14.r),
                      ),
                      ContainerShimmer(
                        width: 150.w,
                        height: 39.h,
                        borderRadius: .circular(14.r),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: .symmetric(
                    horizontal: AppSizes.baseHorizontalPadding,
                  ),
                  child: ContainerShimmer(
                    width: double.infinity,
                    height: 120.h,
                    borderRadius: .only(
                      topLeft: .circular(20.r),
                      topRight: .circular(20.r),
                      bottomLeft: .circular(20.r),
                    ),
                  ),
                ),
                SizedBox(height: 29.h),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => ContainerShimmer(
                      width: double.infinity,
                      height: constraints.maxHeight,
                      borderRadius: .circular(25.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VoiceRecorderBarShimmer(),
          ),
        ],
      ),
    );
  }
}
