import 'dart:math' as math;

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';
import 'package:flutter/foundation.dart';

import '../models/encryption_result.dart';
import '../models/imported_file.dart';
import 'encrypted_png.dart';

/// كل التعامل مع التشفير وفك التشفير بيحصل من هنا.
///
/// الشاشات بتستدعي الدوال دي بس ومش عارفة أي حاجة عن
/// الخوارزميات، فالتبديل من مكان وهمي لحقيقي بيحصل
/// في الملف ده لوحده.
///
/// التشفير حقيقي: مفتاح بيتطلع من كلمة السر بـ PBKDF2
/// (HMAC-SHA256)، وبعدها البيانات بتتشفّر بـ AES-256-GCM،
/// والـ tag بيتحفظ جوه الحزمة عشان أي تعديل فيها يتكشف.
///
/// شكل الحزمة (CPX1)، من أول بايت:
///
/// | البايتات | المحتوى                        |
/// |----------|--------------------------------|
/// | 0..3     | ماجيك "CPX1" (إصدار 1)         |
/// | 4..7     | عدد لفات PBKDF2 (uint32 BE)    |
/// | 8..23    | الملح، 16 بايت                 |
/// | 24..35   | الـ nonce، 12 بايت             |
/// | 36..     | النص المشفّر + الـ tag (16 بايت) |
///
/// الـ nonce والملح بيتولدوا عشوائي لكل عملية، فالملفين
/// اللي بيتشفّروا بنفس كلمة السر بيختلفوا.
///
/// الحزمة نفسها بتتحفظ في بكسلات صورة PNG ضوضاء
/// ([EncryptedPng])، فالملف اللي المستخدم بيحفظه صورة
/// ضوضاء حقيقية، والتطبيق يقرا بكسلاتها ويرجّع الحزمة.
/// لازم تتبعت كملف/مستند من غير ضغط أو تغيير مقاس.
class EncryptionService {
  const EncryptionService();

  /// الخوارزمية اللي التطبيق بيعرضها في شاشة النتيجة.
  static const algorithm = 'AES-256-GCM';

  /// طريقة اشتقاق المفتاح من كلمة السر.
  static const keyDerivation = 'PBKDF2-HMAC-SHA256';

  /// أول أربع بايتات في كل حزمة: "CPX1".
  ///
  /// الحرف الأخير هو رقم الإصدار، فأي إصدار جديد بيتكتب هنا
  /// ومحدش بيقرا حزمة مش عارفها.
  static const magic = <int>[0x43, 0x50, 0x58, 0x31];

  /// إصدار شكل الحزمة اللي الملف ده بيكتبه.
  static const formatVersion = 1;

  /// عدد لفات PBKDF2 (التوصية الحالية لـ HMAC-SHA256).
  static const iterations = 210000;

  /// أقصى عدد لفات بنقبله من حزمة، عشان ملف متلاعب بيه
  /// ما يخلّيش فك التشفير يفضل شغال للأبد.
  static const maxIterations = 5000000;

  static const saltLength = 16;
  static const nonceLength = 12;
  static const keyLength = 32;
  static const tagLength = 16;

  /// طول الهيدر: ماجيك (4) + لفات (4) + ملح (16) + nonce (12).
  static const headerLength = 4 + 4 + saltLength + nonceLength;

  static final AesGcm _aes = AesGcm.with256bits(nonceLength: nonceLength);

  static final Pbkdf2 _pbkdf2 = Pbkdf2.hmacSha256(
    iterations: iterations,
    bits: keyLength * 8,
  );

  /// تشفير صورة بكلمة سر.
  ///
  /// بترجّع الحزمة الجاهزة للحفظ في [EncryptionResult.payload]،
  /// واسمها المقترح في [EncryptionResult.fileName].
  ///
  /// الحساب كله بيحصل في isolate تاني ([compute]): اشتقاق المفتاح
  /// لوحده ٢١٠ ألف لفة، فلو اشتغل على الـ isolate الرئيسي الشاشة
  /// بتتجمّد ثانية كاملة ومؤشر الانتظار ما بيتحركش. على الويب
  /// [compute] بينفّذ في نفس الـ isolate، لكن التشفير نفسه هناك
  /// بيحصل في WebCrypto (شوف [Cryptography.instance]) وبيقطع
  /// الشغل على الـ event loop، فالواجهة بتفضل حيّة.
  Future<EncryptionResult> encryptImage({
    required ImportedFile file,
    required String password,
  }) {
    return compute(
      _runCryptoJob,
      _CryptoJob(
        encrypt: true,
        name: file.name,
        bytes: file.bytes,
        password: password,
      ),
    );
  }

  /// نفس [encryptImage] بس من غير ما تنقل الشغل لـ isolate تاني.
  Future<EncryptionResult> _encryptNow({
    required ImportedFile file,
    required String password,
  }) async {
    final salt = randomBytes(saltLength);
    final key = await _deriveKey(
      password: password,
      salt: salt,
      iterations: iterations,
    );

    final nonce = randomBytes(nonceLength);
    final secretBox = await _aes.encrypt(
      file.bytes,
      secretKey: key,
      nonce: nonce,
    );

    final package = _buildPackage(
      iterations: iterations,
      salt: salt,
      nonce: nonce,
      cipherText: secretBox.cipherText,
      tag: secretBox.mac.bytes,
    );

    // العلبة: نفس الحزمة، بس مكتوبة في بكسلات صورة PNG.
    final encryptedImage = EncryptedPng.encode(package);

    return EncryptionResult(
      algorithm: algorithm,
      keyDerivation: keyDerivation,
      entropy: _shannonEntropy(package),
      hexPreview: _hexPreview(secretBox.cipherText),
      payload: encryptedImage,
      fileName: packageNameFor(file.name),
    );
  }

  /// فك تشفير حزمة مشفّرة بكلمة سر.
  ///
  /// بترجع نتيجة فيها [EncryptionResult.error] لو كلمة السر غلط
  /// أو الحزمة اتغيّرت أو مش حزمة ChiperPix أصلًا. مش بترمي
  /// استثناء، عشان الشاشة تعرض الرسالة من غير ما التطبيق يقع.
  Future<EncryptionResult> decryptPackage({
    required ImportedFile file,
    required String password,
  }) {
    return compute(
      _runCryptoJob,
      _CryptoJob(
        encrypt: false,
        name: file.name,
        bytes: file.bytes,
        password: password,
      ),
    );
  }

  /// نفس [decryptPackage] بس في نفس الـ isolate.
  Future<EncryptionResult> _decryptNow({
    required ImportedFile file,
    required String password,
  }) async {
    final package = _packageBytesFrom(file.bytes);

    if (package.length < headerLength + tagLength) {
      return _failure(
        'This file was not encrypted with ChiperPix, or it was changed. '
        'Choose the original encrypted file.',
      );
    }
    for (var index = 0; index < magic.length; index++) {
      if (package[index] != magic[index]) {
        return _failure(
          'This file was not encrypted with ChiperPix, or it was changed. '
          'Choose the original encrypted file.',
        );
      }
    }

    final rounds = ByteData.sublistView(package).getUint32(4, Endian.big);
    if (rounds < 1 || rounds > maxIterations) {
      return _failure(
        'This file cannot be opened by this version of ChiperPix.',
      );
    }

    final salt = package.sublist(8, 8 + saltLength);
    final nonce = package.sublist(8 + saltLength, headerLength);
    final cipherText = package.sublist(
      headerLength,
      package.length - tagLength,
    );
    final tag = package.sublist(package.length - tagLength);

    final key = await _deriveKey(
      password: password,
      salt: salt,
      iterations: rounds,
    );

    final List<int> clearText;
    try {
      clearText = await _aes.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(tag)),
        secretKey: key,
      );
    } on SecretBoxAuthenticationError {
      return _failure('Wrong password. Check it and try again.');
    }

    final payload = Uint8List.fromList(clearText);

    return EncryptionResult(
      algorithm: algorithm,
      keyDerivation: keyDerivation,
      entropy: _shannonEntropy(payload),
      hexPreview: _hexPreview(cipherText),
      payload: payload,
      fileName: restoredNameFor(file.name),
    );
  }

  /// الحزمة اللي جوه الملف اللي المستخدم اختاره.
  ///
  /// الملف الجديد صورة PNG فيها الحزمة، ولو المستخدم لسه عنده
  /// حزمة `.cpx` قديمة بنقراها زي ما هي.
  static Uint8List _packageBytesFrom(Uint8List bytes) {
    if (!EncryptedPng.looksLikePng(bytes)) return bytes;

    return EncryptedPng.decode(bytes) ?? Uint8List(0);
  }

  /// اسم الملف اللي بيتحفظ بيه ناتج التشفير.
  ///
  /// بنسيبه `photo.png.cpx.png` مش `photo.png`، عشان يفضل واضح
  /// إن دي حزمة مشفّرة، وعشان فك التشفير يعرف يرجّع الاسم
  /// الأصلي بامتداده.
  static String packageNameFor(String fileName) {
    final name = fileName.trim();
    if (name.isEmpty) return 'chiperpix_package.cpx.png';

    return '$name.cpx.png';
  }

  /// اسم الملف اللي بيتحفظ بيه ناتج فك التشفير.
  ///
  /// لو الحزمة اسمها `photo.png.cpx.png` بيرجع `photo.png`،
  /// ونفس الحكاية مع الحزم القديمة `photo.png.cpx`، ولو الاسم
  /// مش معروف بيلزق `decrypted_` في الأول.
  static String restoredNameFor(String fileName) {
    final name = fileName.trim();
    if (name.isEmpty) return 'decrypted_image';

    final lower = name.toLowerCase();
    if (lower.endsWith('.cpx.png') && name.length > 8) {
      return name.substring(0, name.length - 8);
    }
    if (lower.endsWith('.cpx') && name.length > 4) {
      return name.substring(0, name.length - 4);
    }
    return 'decrypted_$name';
  }

  /// اشتقاق مفتاح AES من كلمة السر والملح.
  ///
  /// عدد اللفات بيتقرا من الحزمة نفسها، فلو الرقم الافتراضي
  /// اتغيّر في المستقبل، الحزم القديمة تفضل تتفتح.
  Future<SecretKey> _deriveKey({
    required String password,
    required List<int> salt,
    required int iterations,
  }) {
    final kdf = iterations == EncryptionService.iterations
        ? _pbkdf2
        : Pbkdf2.hmacSha256(iterations: iterations, bits: keyLength * 8);

    return kdf.deriveKeyFromPassword(password: password, nonce: salt);
  }

  /// تجميع الهيدر + النص المشفّر + الـ tag في حزمة واحدة.
  Uint8List _buildPackage({
    required int iterations,
    required List<int> salt,
    required List<int> nonce,
    required List<int> cipherText,
    required List<int> tag,
  }) {
    final package = Uint8List(headerLength + cipherText.length + tag.length);

    package.setRange(0, magic.length, magic);
    ByteData.sublistView(package).setUint32(4, iterations, Endian.big);
    package.setRange(8, 8 + saltLength, salt);
    package.setRange(8 + saltLength, headerLength, nonce);
    package.setRange(
      headerLength,
      headerLength + cipherText.length,
      cipherText,
    );
    package.setRange(headerLength + cipherText.length, package.length, tag);

    return package;
  }

  /// نتيجة فاشلة الشاشة تقدر تعرضها من غير ما ترمي استثناء.
  EncryptionResult _failure(String message) {
    return EncryptionResult(
      algorithm: algorithm,
      keyDerivation: keyDerivation,
      entropy: 0,
      hexPreview: '',
      payload: Uint8List(0),
      fileName: '',
      error: message,
    );
  }

  /// مقياس العشوائية في البيانات (Shannon entropy) من 0 لـ 8.
  ///
  /// ده حساب حقيقي مش رقم ثابت، وبيتعرض في كارت التفاصيل.
  double _shannonEntropy(Uint8List bytes) {
    if (bytes.isEmpty) return 0;

    final counts = List<int>.filled(256, 0);
    for (final byte in bytes) {
      counts[byte]++;
    }

    var entropy = 0.0;
    for (final count in counts) {
      if (count == 0) continue;
      final probability = count / bytes.length;
      entropy -= probability * (math.log(probability) / math.ln2);
    }
    return entropy;
  }

  /// أول خمس بايتات من النص المشفّر بصيغة سداسية عشرية.
  ///
  /// بناخدها من النص المشفّر مش من أول الملف، لأن أول الملف
  /// هو الهيدر (CPX1) ومش شكله عشوائي زي التصميم.
  String _hexPreview(List<int> bytes) {
    if (bytes.isEmpty) return '--';

    final take = math.min(5, bytes.length);
    return bytes
        .take(take)
        .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');
  }
}

/// الطلب اللي بيتنقل للـ isolate التاني.
///
/// كل اللي فيه بايتات ونص، فبيتنقل بين الـ isolates عادي.
class _CryptoJob {
  const _CryptoJob({
    required this.encrypt,
    required this.name,
    required this.bytes,
    required this.password,
  });

  /// تشفير ولا فك تشفير.
  final bool encrypt;

  /// اسم الملف، بيتحسب منه اسم الناتج.
  final String name;

  /// بايتات الملف زي ما هي.
  final Uint8List bytes;

  /// كلمة السر.
  final String password;
}

/// نقطة الدخول اللي [compute] بينفّذها في الـ isolate التاني.
Future<EncryptionResult> _runCryptoJob(_CryptoJob job) {
  const service = EncryptionService();
  final file = ImportedFile(name: job.name, bytes: job.bytes);

  return job.encrypt
      ? service._encryptNow(file: file, password: job.password)
      : service._decryptNow(file: file, password: job.password);
}
