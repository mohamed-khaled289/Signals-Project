import 'dart:typed_data';

/// نوع العملية اللي المستخدم طالبها.
enum EncryptionMode {
  encrypt,
  decrypt;

  bool get isEncrypt => this == EncryptionMode.encrypt;
}

/// نتيجة عملية التشفير أو فك التشفير.
///
/// البيانات دي هي اللي شاشة النتيجة بتعرضها، وهي اللي
/// الخدمة بترجّعها بعد ما تخلص شغلها.
class EncryptionResult {
  const EncryptionResult({
    required this.algorithm,
    required this.keyDerivation,
    required this.entropy,
    required this.hexPreview,
    required this.payload,
    required this.fileName,
    this.error,
  });

  /// اسم خوارزمية التشفير اللي اتستخدمت.
  final String algorithm;

  /// طريقة اشتقاق المفتاح من كلمة السر.
  final String keyDerivation;

  /// مقياس العشوائية في الملف الناتج، من 0 لـ 8.
  final double entropy;

  /// أول خمس بايتات من النص المشفّر، للعرض بس.
  final String hexPreview;

  /// الملف الناتج نفسه.
  final Uint8List payload;

  /// الاسم المقترح للملف لما المستخدم يحمّله.
  final String fileName;

  /// رسالة الخطأ لو العملية فشلت (كلمة سر غلط أو ملف تالف).
  ///
  /// القيمة دي `null` معناها إن العملية نجحت.
  final String? error;

  /// هل العملية نجحت؟ الشاشات بتسأل على دي قبل ما تعرض النتيجة.
  bool get isSuccess => error == null;

  /// قيمة العشوائية بنفس الشكل اللي في التصميم (7.98).
  String get entropyLabel => entropy.toStringAsFixed(2);

  /// أول خمس بايتات في السطر وبعدها نقط.
  String get hexPreviewLabel => '$hexPreview...';
}
