import 'package:flutter/material.dart';

import '../core/core.dart';
import 'password_field.dart';
import 'primary_gradient_button.dart';
import 'decrypt_success_strip.dart';

/// الجزء السفلي من الشاشة الرئيسية: كلمة السر، زر الحركة،
/// وسطر النجاح بعد فك التشفير.
class HomeActionSection extends StatelessWidget {
  const HomeActionSection({
    required this.isEncrypt,
    required this.passwordController,
    required this.isWorking,
    required this.showSuccess,
    required this.onSubmit,
    required this.onSave,
    super.key,
  });

  /// هل التاب المفتوح هو تاب التشفير؟
  final bool isEncrypt;

  /// حقل كلمة السر اللي بيملكه الـ controller.
  final TextEditingController passwordController;

  /// هل فيه عملية شغالة؟ الزر بيعرض دايرة تحميل.
  final bool isWorking;

  /// هل نعرض سطر النجاح تحت الزر؟
  final bool showSuccess;

  /// بيتنده وقت ما المستخدم يدوس على الزر.
  final VoidCallback onSubmit;

  /// حفظ الصورة بعد فك التشفير.
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // SizedBox(
        //   height: AppSpacing.successStripSlotHeight,
        //   child: showSuccess ? const DecryptSuccessStrip() : null,
        // ),
        PasswordField(controller: passwordController),
        SizedBox(height: AppSpacing.actionButtonTopGap),
        PrimaryGradientButton(
          label: isEncrypt ? 'Encrypt Image' : 'Decrypt Image',
          svgIcon: AppAssets.encryptLockIcon,
          gradient: AppColors.actionButtonGradient,
          isLoading: isWorking,
          labelWidth: AppSpacing.actionButtonLabelWidth,
          onPressed: onSubmit,
        ),
        SizedBox(height: AppSpacing.saveButtonTopGap),
        SizedBox(
          height: AppSpacing.downloadButtonHeight,
          child: showSuccess
              ? PrimaryGradientButton(
                  label: 'Download Image',
                  icon: AppIcons.download,
                  gradient: AppColors.downloadGradient,
                  height: AppSpacing.downloadButtonHeight,
                  radius: AppSpacing.downloadButtonRadius,
                  minWidth: 0,
                  textStyle: AppTextStyles.downloadButton,
                  labelWidth: AppSpacing.actionButtonLabelWidth,
                  onPressed: onSave,
                )
              : null,
        ),
        SizedBox(height: AppSpacing.bottomSafeGap),
      ],
    );
  }
}
