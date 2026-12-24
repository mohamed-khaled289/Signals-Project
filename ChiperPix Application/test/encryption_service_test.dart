import 'dart:typed_data';

import 'package:chiperpix/models/imported_file.dart';
import 'package:chiperpix/services/encrypted_png.dart';
import 'package:chiperpix/services/encryption_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// تيستات التشفير الحقيقي: الحزمة بتتفتح بنفس كلمة السر،
/// وبترفض كلمة السر الغلط والملف المتلاعب بيه من غير ما ترمي
/// استثناء. والحزمة بقت بتتحفظ جوه صورة PNG.
void main() {
  const service = EncryptionService();
  const password = 'correct horse battery staple';

  Uint8List sampleBytes() {
    return Uint8List.fromList(
      List<int>.generate(4096, (index) => (index * 37 + 11) % 256),
    );
  }

  test('التشفير وفك التشفير بيرجّعوا نفس البايتات', () async {
    final original = sampleBytes();
    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: original),
      password: password,
    );

    expect(encrypted.isSuccess, isTrue);
    expect(encrypted.error, isNull);
    expect(encrypted.fileName, 'photo.png.cpx.png');
    expect(encrypted.algorithm, EncryptionService.algorithm);
    expect(encrypted.keyDerivation, EncryptionService.keyDerivation);

    // اللي بيتحفظ صورة PNG عادية، مش حزمة بايتات.
    expect(EncryptedPng.looksLikePng(encrypted.payload), isTrue);
    expect(encrypted.payload, isNot(equals(original)));

    // المعاينة الست عشرية بتبدأ من النص المشفّر، مش من هيدر الحزمة.
    final package = EncryptedPng.decode(encrypted.payload)!;
    final previewBytes = package.sublist(
      EncryptionService.headerLength,
      EncryptionService.headerLength + 5,
    );
    final previewHex = previewBytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');
    expect(encrypted.hexPreviewLabel, '$previewHex...');
    expect(encrypted.hexPreviewLabel.startsWith('43 50 58 31'), isFalse);

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: encrypted.fileName, bytes: encrypted.payload),
      password: password,
    );

    expect(decrypted.isSuccess, isTrue);
    expect(decrypted.payload, equals(original));
    expect(decrypted.fileName, 'photo.png');
  });

  test('الحزمة فيها هيدر CPX1 وملح وnonce عشوائيين', () async {
    final original = sampleBytes();

    final first = await service.encryptImage(
      file: ImportedFile(name: 'a.png', bytes: original),
      password: password,
    );
    final second = await service.encryptImage(
      file: ImportedFile(name: 'a.png', bytes: original),
      password: password,
    );

    final firstPackage = EncryptedPng.decode(first.payload)!;
    final secondPackage = EncryptedPng.decode(second.payload)!;

    final header = firstPackage.sublist(0, EncryptionService.headerLength);
    expect(
      header.sublist(0, EncryptionService.magic.length),
      EncryptionService.magic,
    );

    final rounds = ByteData.sublistView(
      firstPackage,
    ).getUint32(4, Endian.big);
    expect(rounds, EncryptionService.iterations);

    // نفس الملف ونفس كلمة السر، بس الملح والـ nonce عشوائيين
    // فالحزمتين لازم يختلفوا.
    expect(first.payload, isNot(equals(second.payload)));

    final firstSalt = firstPackage.sublist(
      8,
      8 + EncryptionService.saltLength,
    );
    final secondSalt = secondPackage.sublist(
      8,
      8 + EncryptionService.saltLength,
    );
    expect(firstSalt, isNot(equals(secondSalt)));
  });

  test('الحزمة القديمة .cpx لسه بتتفتح', () async {
    final original = sampleBytes();
    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: original),
      password: password,
    );

    // زي ما لو المستخدم لسه عنده ملف اتحفظ بالإصدار القديم.
    final rawPackage = EncryptedPng.decode(encrypted.payload)!;

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: 'photo.png.cpx', bytes: rawPackage),
      password: password,
    );

    expect(decrypted.isSuccess, isTrue);
    expect(decrypted.payload, equals(original));
    expect(decrypted.fileName, 'photo.png');
  });

  test('كلمة سر غلط بترجع فشل واضح من غير استثناء', () async {
    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: sampleBytes()),
      password: password,
    );

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: encrypted.fileName, bytes: encrypted.payload),
      password: 'wrong password',
    );

    expect(decrypted.isSuccess, isFalse);
    expect(decrypted.error, isNotNull);
    expect(decrypted.payload, isEmpty);
  });

  test('صورة متلاعب بيها بترجع فشل واضح من غير استثناء', () async {
    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: sampleBytes()),
      password: password,
    );

    // بنبوّظ بايت في نص الصورة (جوه بياناتها المضغوطة)، فالحزمة
    // اللي جواها مش هتترجع سليمة.
    final tampered = Uint8List.fromList(encrypted.payload);
    tampered[tampered.length ~/ 2] ^= 0xFF;

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: encrypted.fileName, bytes: tampered),
      password: password,
    );

    expect(decrypted.isSuccess, isFalse);
    expect(decrypted.error, isNotNull);
  });

  test('ملف مش حزمة ChiperPix بيرجع فشل واضح', () async {
    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: 'notes.txt', bytes: sampleBytes()),
      password: password,
    );

    expect(decrypted.isSuccess, isFalse);
    expect(decrypted.error, isNotNull);
  });
}
