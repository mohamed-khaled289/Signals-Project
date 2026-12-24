import 'package:flutter/material.dart';

import '../core/core.dart';

/// الدايرة الخضرا اللي فيها علامة صح.
///
/// بتستخدم في شاشة النتيجة فوق العنوان، وفي رسالة
/// نجاح فك التشفير تحت الزر.
class SuccessBadge extends StatelessWidget {
  const SuccessBadge({this.size, super.key});

  /// قطر الدايرة. لما تيجي null بناخد مقاس شاشة النتيجة.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size ?? AppSpacing.encryptionResultCheckSize;

    return Container(
      width: badgeSize,
      height: badgeSize,
      decoration: const BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
      ),
      child: Icon(
        AppIcons.check,
        size: badgeSize * AppSpacing.successBadgeIconScale,
        color: AppColors.white,
      ),
    );
  }
}
