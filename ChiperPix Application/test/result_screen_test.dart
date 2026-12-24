import 'dart:typed_data';

import 'package:chiperpix/models/encryption_result.dart';
import 'package:chiperpix/models/imported_file.dart';
import 'package:chiperpix/screens/result/result_screen.dart';
import 'package:chiperpix/services/encryption_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_bytes.dart';

/// شاشة النتيجة بتعرض قيم التشفير الحقيقية، والكلام الطويل
/// (زي اسم الـ KDF) بيدخل في الكارت من غير overflow.
void main() {
  // التشفير بيحصل بره الـ fake async بتاع testWidgets،
  // لأن PBKDF2 بيستنى مؤقتات حقيقية بين اللفات.
  late EncryptionResult result;
  late EncryptionResult restoredResult;

  setUpAll(() async {
    result = await const EncryptionService().encryptImage(
      file: ImportedFile(
        name: 'photo.png',
        bytes: Uint8List.fromList(List<int>.generate(2048, (i) => i % 256)),
      ),
      password: 'secret-password',
    );

    // حزمة حقيقية جواها صورة PNG، عشان نشوف الصورة اللي رجعت.
    final package = await const EncryptionService().encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: tinyPngBytes),
      password: 'secret-password',
    );
    restoredResult = await const EncryptionService().decryptPackage(
      file: ImportedFile(name: 'photo.png.cpx', bytes: package.payload),
      password: 'secret-password',
    );
  });

  testWidgets('شاشة النتيجة بتعرض قيم التشفير الحقيقية', (tester) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: ResultScreen(result: result, mode: EncryptionMode.encrypt),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('AES-256-GCM'), findsOneWidget);
    expect(find.text('PBKDF2-HMAC-SHA256'), findsOneWidget);
    expect(find.text('Download Encrypted Package'), findsOneWidget);
    // زر بينقّل المستخدم لفك التشفير والملف محمّل.
    expect(find.text('Decrypt This Image'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('صورة النتيجة هي نفس صورة الحزمة المشفّرة', (tester) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: ResultScreen(result: result, mode: EncryptionMode.encrypt),
        ),
      ),
    );
    await tester.pump();

    // صورة الضوضاء الحقيقية المحفوظة PNG هي نفسها الحزمة المشفّرة،
    // بتتعرض زي ما هي بالظبط.
    final noise = tester.widget<Image>(find.byType(Image));
    expect(
      (noise.image as MemoryImage).bytes,
      equals(result.payload),
    );
    expect(noise.fit, BoxFit.cover);
    expect(noise.filterQuality, FilterQuality.none);
  });

  testWidgets('شاشة فك التشفير بتعرض الصورة اللي رجعت', (tester) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: ResultScreen(
            result: restoredResult,
            mode: EncryptionMode.decrypt,
          ),
        ),
      ),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));

    // الصورة بتتفك بعرض الصندوق بس (ResizeImage حوالين
    // MemoryImage)، والبابتات اللي بتترسم هي اللي رجعت من
    // فك التشفير.
    final provider = image.image;
    expect(provider, isA<ResizeImage>());
    expect(
      (provider as ResizeImage).imageProvider,
      isA<MemoryImage>(),
    );
    expect(
      ((provider).imageProvider as MemoryImage).bytes,
      equals(restoredResult.payload),
    );
    expect(provider.width, isNotNull);
    expect(find.text('Image Decrypted Successfully!'), findsOneWidget);
    expect(find.text('Encrypt This Image'), findsOneWidget);
  });

  testWidgets('الصورة في شاشة النتيجة بتظهر كاملة بنسبها', (tester) async {
    tester.view.physicalSize = const Size(395, 854);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(395, 854),
        builder: (context, child) => MaterialApp(
          home: ResultScreen(
            result: restoredResult,
            mode: EncryptionMode.decrypt,
          ),
        ),
      ),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));

    // نفس قاعدة الصندوق: الصورة كلها بنسبها، مفيش قص ولا استطالة.
    expect(image.fit, BoxFit.contain);
  });
}
