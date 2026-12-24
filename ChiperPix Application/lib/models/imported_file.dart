import 'dart:typed_data';

/// الملف اللي المستخدم اختاره من جهازه.
///
/// الشاشة بتعرض الاسم والحجم بس، والبايتات بتتبعت
/// للخدمة وقت التشفير أو فك التشفير.
class ImportedFile {
  const ImportedFile({
    required this.name,
    required this.bytes,
  });

  /// اسم الملف زي ما هو على الجهاز.
  final String name;

  /// محتوى الملف.
  final Uint8List bytes;

  /// حجم الملف بالكيلوبايت، بيتعرض جنب الاسم.
  String get sizeLabel {
    final kilobytes = bytes.lengthInBytes / 1024;
    if (kilobytes < 1024) {
      return '${kilobytes.toStringAsFixed(0)} KB';
    }
    return '${(kilobytes / 1024).toStringAsFixed(1)} MB';
  }
}
