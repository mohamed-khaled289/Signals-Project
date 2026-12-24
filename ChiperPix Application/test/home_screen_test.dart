import 'package:chiperpix/core/core.dart';
import 'package:chiperpix/models/imported_file.dart';
import 'package:chiperpix/models/encryption_result.dart';
import 'package:chiperpix/screens/home/home_controller.dart';
import 'package:chiperpix/screens/home/home_screen.dart';
import 'package:chiperpix/screens/result/result_screen.dart';
import 'package:chiperpix/services/encryption_service.dart';
import 'package:chiperpix/widgets/primary_gradient_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chiperpix/main.dart';

import 'test_bytes.dart';

/// تيستات الشاشة الرئيسية بعد ما الحالة اتنقلت للـ controller:
/// التابين بيعرضوا الكلام الصح، والزر بيقول للمستخدم يستورد
/// ملف قبل ما يشغّل أي حاجة.
void main() {
  // نتيجة تشفير حقيقية عشان شاشة النتيجة تعرض قيمها.
  late EncryptionResult encryptedResult;

  setUpAll(() async {
    encryptedResult = await const EncryptionService().encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: tinyPngBytes),
      password: 'secret-password',
    );
  });

  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ChiperPixApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets('تاب التشفير بيعرض عنوان وصندوق اختيار صورة', (tester) async {
    await openHome(tester);

    expect(find.text('Import image'), findsOneWidget);
    expect(find.text('Choose a photo from your device'), findsOneWidget);
    expect(find.text('Enter Password'), findsOneWidget);
    expect(find.byType(PrimaryGradientButton), findsOneWidget);
  });

  testWidgets('التبديل لتاب فك التشفير بيغيّر الكلام', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Decrypt'));
    await tester.pumpAndSettle();

    expect(find.text('Import Encrypted Package'), findsOneWidget);
    expect(find.text('Choose your encrypted file'), findsOneWidget);
    expect(find.text('Import image'), findsNothing);
  });

  testWidgets('الضغط على الزر من غير ملف بيطلب ملف', (tester) async {
    await openHome(tester);

    await tester.tap(find.byType(PrimaryGradientButton));
    await tester.pumpAndSettle();

    expect(find.text('Import a file first.'), findsOneWidget);
  });

  testWidgets('الشاشة بتفتح على فك التشفير والملف محمّل جاهز', (tester) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: HomeScreen(
            arguments: HomeRouteArguments(
              decrypt: true,
              file: ImportedFile(
                name: 'photo.png.cpx.png',
                bytes: fakePackageBytes(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // تاب فك التشفير مفتوح، والملف ظاهر باسمه جوه الصندوق.
    expect(find.text('Import Encrypted Package'), findsNothing);
    expect(find.text('photo.png.cpx.png'), findsOneWidget);
    // عنوان الشاشة وزر الحركة الاتنين بيتكلموا عن فك التشفير.
    expect(find.text('Decrypt Image'), findsNWidgets(2));
    expect(find.byIcon(AppIcons.importImage), findsNothing);
    // الحالة دي مالهاش شاشة تحتها، فمفيش سهم رجوع في الشريط.
    expect(find.byIcon(AppIcons.back), findsNothing);
  });

  testWidgets('الشاشة العادية فيها سهم رجوع في الشريط', (tester) async {
    await openHome(tester);

    expect(find.byIcon(AppIcons.back), findsOneWidget);
  });

  testWidgets('شاشة النتيجة بترجّع التاب والملف بدل ما تفتح شاشة جديدة', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    HomeRouteArguments? returned;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async {
                    returned = await Navigator.of(context)
                        .push<HomeRouteArguments>(
                      MaterialPageRoute<HomeRouteArguments>(
                        builder: (_) => ResultScreen(
                          result: encryptedResult,
                          mode: EncryptionMode.encrypt,
                        ),
                      ),
                    );
                  },
                  child: const Text('result'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('result'));
    await tester.pumpAndSettle();
    expect(find.text('Encryption Result'), findsOneWidget);

    await tester.tap(find.text('Decrypt This Image'));
    await tester.pumpAndSettle();

    // شاشة النتيجة اتقفلت، ورجّعت التاب والملف للشاشة اللي تحتها
    // بدل ما تفتح نسخة تانية من شاشة فك التشفير.
    expect(find.text('Encryption Result'), findsNothing);
    expect(returned, isNotNull);
    expect(returned!.decrypt, isTrue);
    expect(returned!.file.name, 'photo.png.cpx.png');
    expect(returned!.file.bytes, encryptedResult.payload);
  });

  testWidgets('الـ controller بيحوّل التاب والملف من غير route جديد', (
    tester,
  ) async {
    final controller = HomeController();
    addTearDown(controller.dispose);

    controller.continueWith(
      decrypt: true,
      file: ImportedFile(name: 'photo.png.cpx.png', bytes: fakePackageBytes()),
    );

    expect(controller.isEncrypt, isFalse);
    expect(controller.tabIndex, HomeController.decryptTab);
    expect(controller.pickedFile?.name, 'photo.png.cpx.png');
    expect(controller.decryptSucceeded, isFalse);
    expect(controller.passwordController.text, isEmpty);
  });
}
