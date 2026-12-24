import 'package:flutter_screenutil/flutter_screenutil.dart';

/// المقاسات والمسافات والزوايا من التصميم.
///
/// كل رقم هنا مأخوذ من شاشة التصميم 393 × 852 بنفس الوحدة،
/// يعني 28 هنا = 28 بكسل في التصميم، وبعد كده بيتحوّل لوحدة
/// من وحدات flutter_screenutil حسب نوعه:
///
/// - العرض الأفقي بـ `.w`
/// - الارتفاع والمسافات الرأسية بـ `.h`
/// - الزوايا وأحجام الأيقونات بـ `.r`
/// - أحجام الخطوط بـ `.sp`
///
/// القيم بقت getters مش const، لأن التحويل بيحتاج مقاس
/// الشاشة اللي بيتحدد وقت التشغيل جوه ScreenUtilInit.
/// على مقاس التصميم بالظبط (393 × 852) النسبة 1، فالنتيجة
/// زي الأرقام دي بالظبط.
abstract final class AppSpacing {
  static const designWidth = 393.0;
  static const designHeight = 852.0;

  /// أقصى عرض للمحتوى على الشاشات العريضة (تابلت / ويب).
  ///
  /// ده مش مقاس من التصميم، ده حد أقصى للّيأوت، فمش بيتحول
  /// بوحدات الشاشة: لو اتكبّر مع العرض، المحتوى هيفضل يتفرّد
  /// على شاشة 1200 بكسل بدل ما يفضل في النص بعرض مقروء.
  static const maxContentWidth = 420.0;

  // حشوة الصفحة من الناحيتين.
  static double get pageHorizontal => 24.w;

  // شريط العنوان فوق: مسافة من فوق وارتفاع السطر.
  static double get headerTop => 12.h;
  static double get headerHeight => 48.h;
  static double get headerIconSize => 24.r;

  /// الحشوة حوالين سهم الرجوع عشان مساحة اللمس تكبر.
  static double get headerIconPadding => 0.r;

  // شريط التبديل بين التشفير وفك التشفير.
  static double get tabBarTop => 7.h;
  static double get tabBarHeight => 48.h;
  static double get tabBarPadding => 1.r;
  static double get tabBarGap => 3.w;
  static double get tabRadius => 6.r;
  static double get tabTextSize => 16.sp;

  // قائمة مصادر الصورة اللي بتطلع من تحت.
  static double get sheetMargin => 12.r;
  static double get sheetPadding => 18.r;
  static double get sheetRadius => 24.r;
  static double get sheetBorderWidth => 1.r;
  static double get sheetHandleWidth => 42.w;
  static double get sheetHandleHeight => 4.r;
  static double get sheetTitleTopGap => 14.h;
  static double get sheetRowGap => 6.h;
  static double get sheetRowPadding => 14.r;
  static double get sheetRowRadius => 16.r;
  static double get sheetIconBox => 40.r;
  static double get sheetIconSize => 20.r;
  static double get sheetIconGap => 14.w;

  // صندوق إدخال الملف المتقطع.
  static double get dropZoneTop => 58.h;
  static double get addImageCardHeight => 197.h;
  static double get addImageCardRadius => 16.r;
  static double get addImageTileHeight => 100.h;
  static double get addImageTileRadius => 10.r;
  static double get addImageTileGap => 17.w;
  static double get addImageIconSizefordecryption => 40.r;
  static double get addImageIconSizeforencryption => 16.r;

  static double get dropZoneHeight => 200.h;
  static double get dropZoneRadius => 20.r;
  static double get dropZoneBorderWidth => 1.5.r;
  static double get dropZoneDashLength => 6.r;
  static double get dropZoneGapLength => 4.r;
  static double get dropZoneIconSize => 46.r;

  /// مقاس علامة تاب فك التشفير في الصندوق وهو فاضي.
  static double get dropZoneGlyphSize => 50.r;

  /// ارتفاع علامة تاب التشفير في الصندوق وهو فاضي.
  static double get dropZoneLogoHeight => 113.r;
  static double get dropZoneIconTopGap => 26.h;
  static double get dropZoneTitleTopGap => 0.h;
  static double get dropZoneSubtitleTopGap => 0.h;

  /// حشوة الكلام جوه الصندوق من الناحيتين.
  static double get dropZoneContentPadding => 20.w;

  // حقل كلمة السر.
  static double get passwordFieldHeight => 58.h;
  static double get passwordFieldRadius => 16.r;
  static double get passwordFieldPadding => 16.w;
  static double get passwordIconSize => 24.r;
  static double get passwordTextSize => 14.sp;

  /// المسافة بين أيقونة القفل وحقل الكتابة.
  static double get passwordIconGap => 20.w;

  /// حشوة زرار العين اللي بيوري ويخفي كلمة السر.
  static double get passwordEyePadding => 0.w;

  /// المسافة بين آخر عنصر واللي قبله في الشاشة الرئيسية.
  static double get passwordFieldTopGap => 20.h;
  static double get actionButtonTopGap => 21.h;

  // زر الحركة الرئيسي (Encrypt Image / Decrypt Image).
  static double get actionButtonHeight => 54.h;
  static double get actionButtonMinWidth => 230.w;
  static double get actionButtonRadius => 16.r;
  static double get actionButtonTextSize => 14.sp;
  static double get actionButtonPadding => 22.w;
  static double get actionIconSize => 20.r;
  static double get actionIconGap => 28.w;

  /// دايرة الانتظار الصغيرة اللي بتظهر مكان الأيقونة وقت الشغل.
  static double get loadingIndicatorSize => 18.r;
  static double get loadingIndicatorStroke => 2.r;

  // زر التحميل في شاشة النتيجة.
  static double get downloadButtonHeight => 54.h;
  static double get downloadButtonRadius => 16.r;

  // شاشة البداية.
  static double get splashTop => 97.h;
  static double get splashLogoWidth => 298.w;
  static double get splashLogoHeight => 239.h;
  static double get splashTitleTopGap => 70.h;
  static double get splashTitleSize => 40.sp;
  static double get splashTaglineTopGap => 10.h;
  static double get splashTaglineSize => 18.sp;
  static double get splashHiddenTopGap => 280.h;

  // شاشة النتيجة.
  // Encryption Result
  static double get encryptionResultHeaderTop => 12.h;
  static double get encryptionResultImageTop => 24.h;
  static double get encryptionResultImageHeight => 200.h;
  static double get encryptionResultImageRadius => 20.r;
  static double get encryptionResultCheckSize => 32.r;

  // Decryption Result
  static double get decryptionResultHeaderTop => 12.h;
  static double get decryptionResultImageTop => 24.h;
  static double get decryptionResultImageWidth => 310.w;
  static double get decryptionResultImageHeight => 240.h;
  static double get decryptionResultImageRadius => 20.r;

  /// نص الدايرة الخضرا اللي بينزل تحت حافة الصورة.
  static double get resultCheckOverlap => 0.h;
  static double get resultTitleTopGap => 40.h;
  static double get resultTitleSize => 18.sp;
  static double get resultSubtitleTopGap => 12.h;
  static double get resultSubtitleSize => 15.sp;

  // كارت التفاصيل.
  static double get detailCardTop => 28.h;
  static double get detailCardPadding => 14.w;
  static double get detailCardVerticalPadding => 0.h;
  static double get detailCardRadius => 16.r;
  static double get detailRowHeight => 45.h;
  static double get detailIconSize => 26.r;
  static double get detailIconGap => 19.w;

  /// المسافة بين اسم الحقل وقيمته في نفس الصف.
  static double get detailValueGap => 12.w;
  static double get detailLabelSize => 14.sp;
  static double get detailValueSize => 14.sp;

  // شريط نجاح فك التشفير تحت الزر.
  static double get successStripTop => 0.h;
  static double get successStripSlotHeight => 44.h;
  static double get saveButtonTopGap => 12.h;
  static double get headerTitleWidth => 190.w;
  static double get actionButtonLabelWidth => 132.w;
  static double get successStripIconSize => 32.r;
  static double get successStripTextSize => 18.sp;
  static double get successStripGap => 38.w;

  /// المسافة من آخر عنصر لآخر الشاشة، بعد ما SafeArea
  /// بتشيل مساحة زرار الهوم على الآيفون.
  static double get bottomSafeGap => 30.h;

  /// الخط الفاصل في كارت التفاصيل خط شعرة، فبيفضل 1 بكسل
  /// منطقي على كل الأجهزة: لو اتكبّر مع الشاشة هيبقى خط تقيل
  /// مش خط فاصل.
  static const dividerThickness = 1.0;

  /// نسبة أيقونة علامة الصح من حجم الدايرة الخضرا.
  static const successBadgeIconScale = 0.6;
}
