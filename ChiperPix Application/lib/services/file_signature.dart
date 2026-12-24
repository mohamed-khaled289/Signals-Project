import 'dart:typed_data';

import 'encryption_service.dart';

/// التعرّف على نوع الملف من أول بايتاته.
///
/// `file_picker` بيرجّع البايتات بس من غير نوع مؤكَّد، والشاشات
/// محتاجة تعرف إذا كانت البايتات دي صورة ترسم، ولا حزمة
/// ChiperPix مشفّرة، ولا أي ملف تاني. البصمة هنا من أول
/// كام بايت، ومن غير أي باكدج زيادة.
abstract final class FileSignature {
  /// هل البايتات دي صورة فلاتر نفسه يقدر يرسمها؟
  ///
  /// الصيغ اللي هنا (PNG وJPEG وGIF وBMP وWebP) هي اللي
  /// `Image.memory` بيرسمها من غير باكدج إضافي.
  static bool isImage(Uint8List bytes) {
    if (bytes.length < 4) return false;

    // PNG
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
    }

    // JPEG
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;

    // GIF
    if (bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38) {
      return true;
    }

    // BMP
    if (bytes[0] == 0x42 && bytes[1] == 0x4D) return true;

    // WebP: "RIFF" في الأول و"WEBP" عند البايت التامن.
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return true;
    }

    return false;
  }

  /// هل البايتات دي حزمة ChiperPix مشفّرة (بتبدأ بـ `CPX1`)؟
  ///
  /// بنقارن الماجيك بس، والباقي بيتأكد منه [EncryptionService]
  /// وقت فك التشفير نفسه.
  static bool isChiperPixPackage(Uint8List bytes) {
    if (bytes.length < EncryptionService.headerLength) return false;

    for (var index = 0; index < EncryptionService.magic.length; index++) {
      if (bytes[index] != EncryptionService.magic[index]) return false;
    }
    return true;
  }
}
