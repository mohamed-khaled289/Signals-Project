import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chiperpix/core/core.dart';
import 'package:chiperpix/models/imported_file.dart';
import 'package:chiperpix/services/encrypted_png.dart';
import 'package:chiperpix/widgets/import_drop_zone.dart';

import 'test_bytes.dart';

/// الصندوق بيعرض الملف نفسه: الصورة المختارة، أو صورة الضوضاء
/// الحقيقية المحفوظة PNG للحزمة المشفّرة، أو الصورة اللي رجعت بعد فك التشفير.
void main() {
  /// بيفتح الصندوق على مقاس التصميم بالظبط (395 × 854).
  Future<void> pumpZone(
    WidgetTester tester, {
    ImportedFile? file,
    Uint8List? restoredBytes,
    String? restoredName,
  }) async {
    tester.view.physicalSize = const Size(
      AppSpacing.designWidth,
      AppSpacing.designHeight,
    );
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(AppSpacing.designWidth, AppSpacing.designHeight),
        builder: (context, child) => MaterialApp(
          home: Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: SizedBox(
                width: 339,
                child: ImportDropZone(
                  title: 'Import image',
                  subtitle: 'Choose a photo from your device',
                  selectedFile: file,
                  restoredBytes: restoredBytes,
                  restoredName: restoredName,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('الصورة المختارة بتترسم جوه الصندوق مكان الأيقونة', (
    tester,
  ) async {
    await pumpZone(
      tester,
      file: ImportedFile(name: 'sunset.png', bytes: tinyPngBytes),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(AppIcons.importImage), findsNothing);

    // الاسم والحجم لسه ظاهرين تحت الصورة.
    expect(find.text('sunset.png'), findsOneWidget);
    expect(find.text('0 KB - tap to change'), findsOneWidget);
  });

  testWidgets(
    'حزمة PNG مشفّرة بتتعرض صورة الضوضاء الحقيقية المحفوظة PNG زي ما هي',
    (tester) async {
      final container = EncryptedPng.encode(
        Uint8List.fromList(List<int>.generate(512, (i) => (i * 31) % 256)),
      );

      await pumpZone(
        tester,
        file: ImportedFile(name: 'photo.png.cpx.png', bytes: container),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('photo.png.cpx.png'), findsOneWidget);
    },
  );

  testWidgets('الحزمة المشفّرة القديمة بتتعرض سطح فاضي', (tester) async {
    await pumpZone(
      tester,
      file: ImportedFile(name: 'secret.png.cpx', bytes: fakePackageBytes()),
    );

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == AppColors.surfaceDeep,
      ),
      findsOneWidget,
    );
    expect(find.byIcon(AppIcons.importImage), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(find.text('secret.png.cpx'), findsOneWidget);
    expect(find.text('2 KB - tap to change'), findsOneWidget);
  });

  testWidgets('بعد فك التشفير الصورة المستعادة هي اللي بتظهر', (tester) async {
    await pumpZone(
      tester,
      file: ImportedFile(name: 'secret.png.cpx', bytes: fakePackageBytes()),
      restoredBytes: tinyPngBytes,
      restoredName: 'secret.png',
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('secret.png'), findsOneWidget);
    expect(find.text('Decrypted - tap to change'), findsOneWidget);
  });

  testWidgets('ملف مش صورة ومش حزمة بيفضل بالأيقونة والاسم والحجم', (
    tester,
  ) async {
    await pumpZone(
      tester,
      file: ImportedFile(name: 'notes.txt', bytes: plainBytes()),
    );

    expect(find.byIcon(AppIcons.importImage), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.text('notes.txt'), findsOneWidget);
    expect(find.text('1 KB - tap to change'), findsOneWidget);
  });

  testWidgets('من غير ملف بيعرض الشعار والعنوان والسطر الصغير', (tester) async {
    await pumpZone(tester);

    // الصندوق الفاضي بيعرض علامة التصميم (SVG)، مش الأيقونة.
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(AppIcons.importImage), findsNothing);
    expect(find.text('Import image'), findsOneWidget);
    expect(find.text('Choose a photo from your device'), findsOneWidget);
  });

  testWidgets('المعاينة بتاخد مساحة الصندوق من غير ما تزوّده', (tester) async {
    await pumpZone(
      tester,
      file: ImportedFile(name: 'sunset.png', bytes: tinyPngBytes),
    );

    final zoneSize = tester.getSize(find.byType(ImportDropZone));
    final imageSize = tester.getSize(find.byType(Image));

    // نفس ارتفاع الصندوق من التصميم (190 على مقاس 395 × 854).
    expect(zoneSize.height, AppSpacing.dropZoneHeight);
    // الصورة جواه، مش طالعة بره ولا مخلّية الصندوق يعلى.
    expect(imageSize.height, lessThan(zoneSize.height));
    expect(imageSize.width, lessThanOrEqualTo(zoneSize.width));
  });

  testWidgets('الصورة العريضة بتظهر كاملة بنسبها من غير قص ولا استطالة', (
    tester,
  ) async {
    await pumpZone(
      tester,
      file: ImportedFile(name: 'wide.png', bytes: widePngBytes),
    );

    final image = tester.widget<Image>(find.byType(Image));

    // contain = الصورة كلها جوه الصندوق بنسبها الأصلية، والفراغ
    // حوالينها بيفضل خلفية. لو رجعت cover تاني، جناب الصورة
    // العريضة بيتقصّوا.
    expect(image.fit, BoxFit.contain);
  });
}
