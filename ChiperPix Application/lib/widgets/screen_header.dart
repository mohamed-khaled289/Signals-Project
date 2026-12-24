import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/core.dart';

/// شريط العنوان اللي فوق كل شاشة: سهم رجوع على الشمال
/// والعنوان في النص.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    required this.title,
    this.onBack,
    this.showBack = true,
    super.key,
  });

  final String title;

  /// هل يظهر سهم الرجوع؟ الشاشة الرئيسية بعد ما تتحوّل من
  /// شاشة النتيجة مش فيها حاجة ترجع لها، فالسهم بيختفي.
  final bool showBack;

  /// لو مش متبعت، السهم بيرجع خطوة واحدة في الـ Navigator.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.headerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showBack)
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.headerIconPadding),
                  child: Icon(
                    AppIcons.back,
                    size: AppSpacing.headerIconSize,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          _buildTitle(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    final words = title.split(' ');

    // أي عنوان مش من كلمتين يتعرض عادي
    if (words.length != 2 || words[1] != 'Image') {
      return Text(title, style: AppTextStyles.screenTitle);
    }

    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 90.w, // عرض ثابت للكلمة الأولى
          child: Text(
            words[0],
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.right,
            softWrap: false,
          ),
        ),
        Text(' ${words[1]}', style: AppTextStyles.screenTitle),
      ],
    );
  }
}
