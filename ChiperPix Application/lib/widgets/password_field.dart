import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/core.dart';

/// حقل كلمة السر اللي تحت الصندوق المتقطع.
///
/// فيه أيقونة قفل على الشمال، وزرار عين على اليمين
/// بيوري ويخفي الكلام، ونفس شكل التصميم بالظبط.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    this.hint = 'Enter your password',
    super.key,
  });

  final TextEditingController controller;
  final String hint;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.passwordFieldHeight,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.passwordFieldPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5725),
        borderRadius: BorderRadius.circular(AppSpacing.passwordFieldRadius),
        border: Border.all(
          color: AppColors.cardBorder.withValues(alpha: 0.7333),
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.encryptLockIcon,
            width: AppSpacing.passwordIconSize,
            height: AppSpacing.passwordIconSize,
            colorFilter: const ColorFilter.mode(
              AppColors.fieldGrey,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(width: AppSpacing.passwordIconGap),
          Expanded(
            child: TextField(
              controller: widget.controller,
              obscureText: _obscured,
              // كلمة السر حروف وأرقام ورموز: بنقول للكيبورد يفتح
              // على الكيبورد العادي، ومنقفلش التصحيح التلقائي
              // عشان مفيش حاجة تغيّر اللي المستخدم بيكتبه.
              keyboardType: TextInputType.text,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              style: AppTextStyles.passwordText,
              cursorColor: AppColors.white,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: AppTextStyles.passwordHint,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _obscured = !_obscured),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.only(left: AppSpacing.passwordEyePadding),
              child: Icon(
                _obscured ? AppIcons.hidePassword : AppIcons.showPassword,
                size: AppSpacing.passwordIconSize,
                color: AppColors.fieldGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
