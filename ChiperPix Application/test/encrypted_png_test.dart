import 'dart:typed_data';

import 'package:chiperpix/models/imported_file.dart';
import 'package:chiperpix/services/encrypted_png.dart';
import 'package:chiperpix/services/encryption_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image_lib;

import 'test_bytes.dart';

/// صورة الضوضاء اللي الحزمة المشفّرة بتتحفظ فيها: بكسلات
/// PNG هي بايتات الحزمة نفسها، والقراءة بترجعها بايت بايت.
void main() {
  const service = EncryptionService();
  const password = 'correct horse battery staple';

  Uint8List sampleBytes({int length = 4096}) {
    return Uint8List.fromList(
      List<int>.generate(length, (index) => (index * 37 + 11) % 256),
    );
  }

  test('صورة ← تشفير ← PNG ← فك تشفير ← نفس الصورة', () async {
    final original = sampleBytes();

    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: original),
      password: password,
    );

    // الملف اللي المستخدم بيحفظه صورة PNG ضوضاء حقيقية:
    // أبعادها أكبر من بكسل واحد، وبكسلاتها هي بايتات الحزمة.
    expect(EncryptedPng.looksLikePng(encrypted.payload), isTrue);
    final picture = image_lib.decodePng(encrypted.payload);
    expect(picture, isNotNull);
    expect(picture!.width, greaterThan(1));
    expect(picture.height, greaterThan(1));

    final package = EncryptedPng.decode(encrypted.payload);
    expect(package, isNotNull);
    expect(
      package!.sublist(0, EncryptionService.magic.length),
      EncryptionService.magic,
    );

    // أول بكسلات الصورة شايلة هيدر العلبة وأول بايتات الحزمة
    // بنفس الترتيب، مش ألوان ضوضاء مرسومة للعرض بس.
    final firstPixel = picture.getPixel(0, 0);
    expect([
      firstPixel.r.toInt(),
      firstPixel.g.toInt(),
      firstPixel.b.toInt(),
    ], EncryptedPng.magic);
    final fourthPixel = picture.getPixel(3, 0);
    expect([
      fourthPixel.r.toInt(),
      fourthPixel.g.toInt(),
      fourthPixel.b.toInt(),
    ], package.sublist(0, 3));

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: encrypted.fileName, bytes: encrypted.payload),
      password: password,
    );

    expect(decrypted.isSuccess, isTrue);
    expect(decrypted.payload, equals(original));
  });

  test('الترميز ثابت: نفس الحزمة = نفس الملف', () {
    final package = sampleBytes(length: 1024);

    final first = EncryptedPng.encode(package);
    final second = EncryptedPng.encode(package);

    expect(first, equals(second));
    expect(EncryptedPng.decode(first), equals(package));
  });

  test('قراءة العلبة بتتحسب مرة واحدة لنفس البايتات', () {
    final png = EncryptedPng.encode(sampleBytes());

    final before = EncryptedPng.debugDecodeCount;
    expect(EncryptedPng.decode(png), isNotNull);
    expect(EncryptedPng.decode(png), isNotNull);

    // القراءة التانية جات من الكاش، مش من الملف.
    expect(EncryptedPng.debugDecodeCount, before + 1);
  });

  test('الحزمة بتترجع كاملة مهما كان طولها', () {
    for (final length in [1, 2, 3, 100, 1000, 5000, 114359]) {
      final package = sampleBytes(length: length);
      final png = EncryptedPng.encode(package);

      expect(EncryptedPng.decode(png), equals(package));
    }
  });

  test('صورة PNG متلاعب ببياناتها بترجع فشل واضح', () async {
    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: sampleBytes()),
      password: password,
    );

    // بنبوّظ بايت جوه بيانات بكسلات الصورة، فالـ CRC
    // مش هيطابق والحزمة مش هتترجع.
    final tampered = Uint8List.fromList(encrypted.payload);
    final start = _chunkDataStart(tampered, 'IDAT');
    tampered[start + 20] ^= 0xFF;

    expect(EncryptedPng.decode(tampered), isNull);

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: encrypted.fileName, bytes: tampered),
      password: password,
    );

    expect(decrypted.isSuccess, isFalse);
    expect(decrypted.error, isNotNull);
  });

  test('صورة PNG من غير الحزمة بترجع فشل واضح', () async {
    final notPackage = image_lib.Image(width: 40, height: 40);
    for (final pixel in notPackage) {
      pixel.setRgb(pixel.x * 6 % 256, pixel.y * 6 % 256, 128);
    }
    final png = Uint8List.fromList(image_lib.encodePng(notPackage));

    expect(EncryptedPng.decode(png), isNull);

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: 'random.png', bytes: png),
      password: password,
    );

    expect(decrypted.isSuccess, isFalse);
    expect(decrypted.error, isNotNull);
  });

  test('الملفات القديمة اللي الحزمة كانت في بكسلاتها لسه بتتفتح', () {
    final package = sampleBytes(length: 3000);

    // بنعيد بناء الإصدار القديم: بايتات الحزمة في قنوات RGB.
    const channels = 3;
    final header = Uint8List(EncryptedPng.headerLength + package.length);
    header.setRange(0, EncryptedPng.magic.length, EncryptedPng.magic);
    header[EncryptedPng.magic.length] = EncryptedPng.version;
    ByteData.sublistView(
      header,
    ).setUint32(EncryptedPng.magic.length + 1, package.length, Endian.big);
    header.setRange(EncryptedPng.headerLength, header.length, package);

    final pixelCount = (header.length / channels).ceil();
    final width = pixelCount;
    final picture = image_lib.Image(width: width, height: 1);
    for (var x = 0; x < width; x++) {
      final offset = x * channels;
      picture.setPixelRgb(
        x,
        0,
        offset < header.length ? header[offset] : 0,
        offset + 1 < header.length ? header[offset + 1] : 0,
        offset + 2 < header.length ? header[offset + 2] : 0,
      );
    }

    final oldStyle = Uint8List.fromList(image_lib.encodePng(picture));

    expect(EncryptedPng.decode(oldStyle), equals(package));
  });

  test('الصورة اللي جواها صورة حقيقية بترجع زي ما هي', () async {
    final encrypted = await service.encryptImage(
      file: ImportedFile(name: 'photo.png', bytes: tinyPngBytes),
      password: password,
    );

    final decrypted = await service.decryptPackage(
      file: ImportedFile(name: encrypted.fileName, bytes: encrypted.payload),
      password: password,
    );

    expect(decrypted.payload, equals(tinyPngBytes));
    expect(decrypted.fileName, 'photo.png');
  });
}

/// مكان أول بايت في بيانات chunk معيّن جوه صورة PNG.
int _chunkDataStart(Uint8List png, String wantedType) {
  var offset = 8;
  while (offset + 12 <= png.length) {
    final length = ByteData.sublistView(
      png,
      offset,
      offset + 4,
    ).getUint32(0, Endian.big);
    final type = String.fromCharCodes(png, offset + 4, offset + 8);
    if (type == wantedType) return offset + 8;
    offset += 12 + length;
  }
  return -1;
}
