import 'package:flutter/material.dart';

import '../../models/encryption_result.dart';
import '../../models/imported_file.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/result/result_screen.dart';
import '../../screens/splash/splash_screen.dart';

/// أسماء الشاشات والتنقّل بينها.
///
/// كل شاشة ليها اسم ثابت هنا، والتنقّل بيبقى بالاسم:
///
/// Navigator.pushNamed(context, AppRoutes.home);
///
/// الشاشات اللي مش محتاجة بيانات بتتبني من [routes]،
/// وشاشة النتيجة محتاجة بيانات، فبتتبني من [onGenerateRoute]
/// والبيانات بتتبعت معاها في [ResultRouteArguments].
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const result = '/result';

  /// الشاشات اللي بتتبني من غير بيانات.
  static final routes = <String, WidgetBuilder>{
    splash: (_) => const SplashScreen(),
  };

  /// الشاشات اللي محتاجة بيانات وهي بتتبني.
  ///
  /// أي اسم مش معروف بيرجع لشاشة البداية بدل ما التطبيق يقع.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name == home) {
      final arguments = settings.arguments;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => HomeScreen(
          arguments: arguments is HomeRouteArguments ? arguments : null,
        ),
      );
    }

    if (settings.name == result) {
      final arguments = settings.arguments;
      if (arguments is ResultRouteArguments) {
        return MaterialPageRoute<HomeRouteArguments>(
          settings: settings,
          builder: (_) => ResultScreen(
            result: arguments.result,
            mode: arguments.mode,
          ),
        );
      }
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const HomeScreen(),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const SplashScreen(),
    );
  }
}

/// البيانات اللي الشاشة الرئيسية محتاجاها لما تتفتح من شاشة
/// النتيجة: التاب اللي يفتح، والملف اللي يتحمّل معاه.
class HomeRouteArguments {
  const HomeRouteArguments({required this.decrypt, required this.file});

  /// هل نفتح على تاب فك التشفير؟
  final bool decrypt;

  /// الملف اللي بيتحمّل في الصندوق على طول.
  final ImportedFile file;
}

/// البيانات اللي شاشة النتيجة محتاجاها وهي بتفتح:
/// نتيجة العملية، ونوعها (تشفير ولا فك تشفير).
class ResultRouteArguments {
  const ResultRouteArguments({required this.result, required this.mode});

  final EncryptionResult result;
  final EncryptionMode mode;
}
