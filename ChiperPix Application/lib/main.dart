import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/core.dart';

void main() {
  // أي خطأ مش متوقع بيتسجل بالكامل في الكونسول بدل ما يضيع:
  // سطر واحد زي "Uncaught Error" من غير الرسالة ولا الـ stack
  // بيخلّي السبب مستحيل يتعرف عليه.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint(
      'ChiperPix: uncaught framework error: ${details.exception}\n'
      '${details.stack}',
    );
  };

  // نفس الحكاية للأخطاء اللي بتحصل في Future محدش مستنيه.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('ChiperPix: uncaught async error: $error\n$stack');
    return true;
  };

  runApp(const ChiperPixApp());
}

/// نقطة بداية التطبيق.
///
/// كل الألوان والنصوص والمسارات جاية من core، والملف ده
/// مش فيه أي تفاصيل تصميم.
///
/// [ScreenUtilInit] هو اللي بيقول للتطبيق كله إن التصميم
/// اتعمل على 395 × 854، فكل `.w` و `.h` و `.r` و `.sp`
/// في المشروع بيتحوّلوا على أساس المقاس ده، والشاشات
/// بتتظبط على أي جهاز.
class ChiperPixApp extends StatelessWidget {
  const ChiperPixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(AppSpacing.designWidth, AppSpacing.designHeight),
      minTextAdapt: true,
      splitScreenMode: false,
      // ScreenUtilInit بيربط افتراضيًا حجم الخط بعرض الشاشة بس، وده
      // بيلغي أثر minTextAdapt. عشان minTextAdapt يشتغل فعلًا، بنخلي
      // الـ sp يستخدم scaleText اللي هو أصغر نسبة بين العرض والارتفاع،
      // فالنص ما يتضخّمش على الشاشات العريضة.
      fontSizeResolver: (fontSize, instance) => fontSize * instance.scaleText,
      builder: (context, child) {
        return MaterialApp(
          title: 'ChiperPix',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: const ColorScheme.dark(
              primary: AppColors.purple,
              secondary: AppColors.cyan,
              surface: AppColors.surface,
            ),
            snackBarTheme: const SnackBarThemeData(
              backgroundColor: AppColors.surface,
              contentTextStyle: TextStyle(color: AppColors.white),
              behavior: SnackBarBehavior.floating,
            ),
          ),
          initialRoute: AppRoutes.splash,
          routes: AppRoutes.routes,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
