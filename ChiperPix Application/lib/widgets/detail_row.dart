import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/core.dart';

/// صف واحد جوه كارت التفاصيل في شاشة النتيجة:
/// أيقونة، اسم الحقل، والقيمة على اليمين.
class DetailRow extends StatelessWidget {
  const DetailRow({
    this.icon,
    this.svgAsset,
    required this.label,
    required this.value,
    this.showDivider = true,
    super.key,
  });

  final IconData? icon;

  /// أيقونة SVG أصلية من التصميم، لو الصف بيستخدمها.
  final String? svgAsset;
  final String label;
  final String value;

  /// آخر صف في الكارت مش بياخد خط فاصل تحته.
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: AppSpacing.detailRowHeight,
          child: Row(
            children: [
              if (svgAsset != null)
                SvgPicture.asset(
                  svgAsset!,
                  width: AppSpacing.detailIconSize,
                  height: AppSpacing.detailIconSize,
                )
              else
                Icon(
                  icon,
                  size: AppSpacing.detailIconSize,
                  color: AppColors.textMuted,
                ),
              SizedBox(width: AppSpacing.detailIconGap),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.detailLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: AppSpacing.detailValueGap),
              Text(
                value,
                style: AppTextStyles.detailValue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: AppSpacing.dividerThickness,
            thickness: AppSpacing.dividerThickness,
            color: AppColors.cardBorder,
          ),
      ],
    );
  }
}
