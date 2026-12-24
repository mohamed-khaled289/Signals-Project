import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// أنماط النصوص من التصميم.
///
/// التصميم بيستخدم Poppins للعناوين وInter لباقي النصوص،
/// وملفات الخطين موجودة في assets/fonts.
///
/// كل حجم خط هنا بـ `.sp` عشان النص يكبر مع الشاشة بنفس نسبة
/// باقي المقاسات، والـ getters دي بدل الـ const لأن المقاس
/// بيتحدد وقت التشغيل من ScreenUtilInit.
abstract final class AppTextStyles {
  static TextStyle get _base =>
      TextStyle(fontFamily: 'Inter', color: AppColors.white, height: 1.2);

  /// عنوان الشريط اللي فوق في كل شاشة.
  static TextStyle get screenTitle => TextStyle(
    fontFamily: 'Inter',
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    height: 24 / 20,
  );

  /// كلمة التاب في شريط التبديل.
  static TextStyle get tabLabel => TextStyle(
    fontSize: AppSpacing.tabTextSize,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500,
    color: AppColors.white,
    height: 28 / 16,
  );

  /// عنوان الصندوق المتقطع (Import image).
  static TextStyle get dropZoneTitle => TextStyle(
    fontFamily: 'Poppins',
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    letterSpacing: 0.6.sp,
    height: 32 / 20,
  );

  /// السطر الصغير تحت عنوان الصندوق.
  static TextStyle get dropZoneSubtitle => TextStyle(
    fontFamily: 'Inter',
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.textDim,
    height: 24 / 16,
  );

  /// كلام حقل كلمة السر قبل ما المستخدم يكتب.
  static TextStyle get passwordHint => TextStyle(
    fontSize: AppSpacing.passwordTextSize,
    fontWeight: FontWeight.w400,
    fontFamily: 'Inter',
    color: AppColors.fieldGrey,
    height: 20 / 14,
  );

  /// كلمة السر بعد ما المستخدم يكتبها.
  static TextStyle get passwordText => TextStyle(
    fontSize: AppSpacing.passwordTextSize,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500,
    color: AppColors.white,
    height: 20 / 14,
  );

  /// نص زر الحركة الرئيسي.
  static TextStyle get actionButton => TextStyle(
    fontSize: AppSpacing.actionButtonTextSize,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    color: AppColors.onPrimary,
    height: 30 / 14,
  );

  /// نص زر التحميل البنفسجي.
  static TextStyle get downloadButton => TextStyle(
    fontFamily: 'Inter',
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.onPrimary,
    height: 30 / 14,
  );

  /// اسم التطبيق في شاشة البداية.
  static TextStyle get splashTitle => TextStyle(
    fontSize: AppSpacing.splashTitleSize,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w700,
    color: Color(0xffFFFFFF),
    letterSpacing: 1.5.sp,
    height: 60 / 40,
  );

  /// السطر اللي تحت اسم التطبيق.
  static TextStyle get splashTagline => TextStyle(
    fontSize: AppSpacing.splashTaglineSize,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w400,
    color: AppColors.splashTagline,
    letterSpacing: 0.54.sp,
    height: 16 / 18,
  );

  /// نص خفيف جدًا تحت سطر شاشة البداية، يا دوب يتشاف
  /// لو حد ركّز عليه.
  static TextStyle get splashHiddenText => TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: const Color(0xFF232425),
    letterSpacing: 0.42.sp,
    height: 16 / 14,
  );

  /// العنوان الأخضر في شاشة النتيجة.
  static TextStyle get resultTitle => TextStyle(
    fontSize: AppSpacing.resultTitleSize,
    fontWeight: FontWeight.w700,
    fontFamily: 'Inter',
    color: AppColors.success,
    height: 28 / 18,
  );

  /// السطر الرمادي تحت العنوان.
  static TextStyle get resultSubtitle => TextStyle(
    fontSize: AppSpacing.resultSubtitleSize,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w400,
    color: AppColors.white,
    letterSpacing: 0.45.sp,
    height: 16 / 15,
  );

  /// اسم الصف في كارت التفاصيل.
  static TextStyle get detailLabel => TextStyle(
    fontSize: AppSpacing.detailLabelSize,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
    height: 17 / 14,
  );

  /// قيمة الصف في كارت التفاصيل.
  static TextStyle get detailValue => TextStyle(
    fontSize: AppSpacing.detailValueSize,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
    height: 17 / 14,
  );

  /// رسالة النجاح اللي تحت الزر في تاب فك التشفير.
  static TextStyle get successStrip => TextStyle(
    fontSize: AppSpacing.successStripTextSize,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    color: AppColors.success,
    height: 28 / 18,
  );

  /// السطر الصغير تحت عنوان صندوق فك التشفير.
  static TextStyle get dropZoneSubtitleDecrypt => TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: const Color(0x66A5A5A5),
    letterSpacing: 0.48.sp,
    height: 1,
  );

  /// النص الافتراضي لأي حاجة مش متحددة.
  static TextStyle get body => _base;
}
