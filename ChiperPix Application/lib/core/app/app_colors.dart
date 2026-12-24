import 'package:flutter/material.dart';

/// ألوان التصميم من Figma.
///
/// القيم دي مأخوذة من شاشات التصميم الجديدة في ملف Mony 2
/// (الشاشات 6 و8 و9، مقاس 393 × 852)، وكل لون هنا هو اللون
/// اللي التصميم بيرسمه فعلًا على الشاشة.
abstract final class AppColors {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  /// خلفية التطبيق الكحلي الغامق.
  static const background = Color(0xFF18191A);

  /// الكروت وحقول كلمة السر وأزرار الشاشة الرئيسية.
  static const surface = Color(0xFF29292D);

  /// أغمق درجة من الكحلي، بتستخدم للحدود والظل تحت الكروت.
  static const surfaceDeep = Color(0xFF29292D);

  /// البنفسجي الأساسي في التطبيق (تاب مفتوح، تدرّج الشعار).
  static const purple = Color(0xFF3563E9);

  /// بنفسجي أفتح بدرجة، بيتحط في نص التدرّج.
  static const purpleLight = Color(0xFF3763E9);

  /// لون زر التحميل في شاشة النتيجة.
  static const buttonPurple = Color(0xFF3563E9);

  /// السماوي المميز، مأخوذ من مربعات الشعار الصغيرة.
  static const cyan = Color(0xFF38E1FF);

  /// الأخضر بتاع علامة النجاح والرسالة اللي تحتها.
  static const success = Color(0xFF11A94D);

  /// النص الفاتح جدًا اللي فوق الأزرار البنفسجي.
  static const onPrimary = Color(0xFFEAFBF0);

  /// نص رمادي فاتح: العنوان الفرعي وكلام الحقول.
  static const textMuted = Color(0xFFD6D6D6);

  /// رمادي أغمق شوية للكلام الثانوي.
  static const textDim = Color(0xFF969696);

  /// التاب المقفول في شريط التبديل.
  static const tabInactive = Color(0xFF29292D);

  /// حدود الصندوق المتقطع اللي بيتحط فيه الملف.
  static const dashedBorder = Color(0xFFD9D9D9);

  /// خلفية صورة الضوضاء المشفّرة.
  static const noiseBackground = Color(0xFF1E1A5C);

  /// رمادي أيقونات ونص حقل كلمة السر.
  static const fieldGrey = Color(0xFF858585);

  /// حدود الكروت وحقل كلمة السر.
  static const cardBorder = Color(0xFF383838);

  /// سطر شاشة البداية اللي تحت الاسم.
  static const splashTagline = Color(0xFFB0B0B0);

  /// التاب المفتوح بقى لون واحد صريح في التصميم الجديد،
  /// فالتدرّج بقى بنفس اللون في الطرفين.
  static const purpleGradient = LinearGradient(
    colors: [purpleLight, purpleLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// تدرّج زر الحركة (Encrypt / Decrypt Image). درجتين
  /// قريبين من بعض عشان الزر يفضل بنفس لون التصميم.
  static const actionButtonGradient = LinearGradient(
    colors: [purple, purple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// تدرّج زر التحميل في شاشة النتيجة.
  static const downloadGradient = LinearGradient(
    colors: [buttonPurple, buttonPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
