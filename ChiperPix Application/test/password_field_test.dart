import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chiperpix/widgets/password_field.dart';

/// كلمة السر مش أرقام بس: الحروف والرموز لازم تعدّي زي ما هي.
void main() {
  testWidgets('حقل كلمة السر بياخد حروف وأرقام ورموز', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: Scaffold(body: PasswordField(controller: controller)),
        ),
      ),
    );

    const secret = r'Pa55!word#$%^&*()_+';
    await tester.enterText(find.byType(TextField), secret);

    expect(controller.text, secret);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.text);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    // مفيش أي فلتر بيقفل الحروف أو الرموز.
    expect(field.inputFormatters, isNull);
    expect(field.obscureText, isTrue);
  });
}
