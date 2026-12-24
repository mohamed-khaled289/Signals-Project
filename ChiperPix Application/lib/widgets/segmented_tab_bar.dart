import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/core.dart';

/// شريط التبديل بين تشفير الصورة وفك تشفيرها.
///
/// الحبة الزرقا بتتحرك بين نصين ثابتين بالظبط، والنصوص
/// مكانها ثابت ما بيتحركش مع التبديل.
class SegmentedTabBar extends StatelessWidget {
  const SegmentedTabBar({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  /// أسماء التابات بالترتيب.
  final List<String> labels;

  /// رقم التاب المفتوح حاليًا.
  final int selectedIndex;

  /// بيتنده وقت ما المستخدم يدوس على تاب.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.tabBarHeight,
      padding: EdgeInsets.all(AppSpacing.tabBarPadding),
      decoration: BoxDecoration(
        color: AppColors.tabInactive.withValues(alpha: 0.5725),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth =
              (constraints.maxWidth -
                  AppSpacing.tabBarGap * (labels.length - 1)) /
              labels.length;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: AppDurations.short,
                curve: Curves.easeOut,
                left: selectedIndex * (tabWidth + AppSpacing.tabBarGap),
                top: 0,
                bottom: 0,
                width: tabWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.purpleGradient,
                    borderRadius: BorderRadius.circular(AppSpacing.tabRadius),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < labels.length; index++) ...[
                    if (index > 0) SizedBox(width: AppSpacing.tabBarGap),
                    SizedBox(
                      width: tabWidth,
                      child: GestureDetector(
                        onTap: () => onChanged(index),
                        behavior: HitTestBehavior.opaque,
                        child: Center(
                          child: Text(
                            labels[index],
                            style: AppTextStyles.tabLabel,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
