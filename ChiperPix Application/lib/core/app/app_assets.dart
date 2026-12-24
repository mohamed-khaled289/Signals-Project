/// مسارات الصور والأيقونات.
///
/// الصور كلها في assets/images، والفولدر متسجّل في pubspec.yaml
/// كفولدر مش كملفات، فأي صورة جديدة تتحط فيه تلاقيها متسجّلة.
abstract final class AppAssets {
  /// شعار التطبيق الأصلي من التصميم، PNG بجودة 4x.
  static const logo = 'assets/images/chiperpix_logo.png';

  /// نفس الشعار، بتستخدمها أيقونات التطبيق.
  static const logoPng = logo;

  /// علامة صندوق اختيار الصورة زي ما هي في التصميم PNG بجودة 4x من التصميم.
  static const importPlaceholder = 'assets/images/chiperpix_mark.png';

  /// علامة تاب فك التشفير في الصندوق وهو فاضي PNG بجودة 4x من التصميم.
  static const importGlyph = 'assets/images/image_placeholder.png';

  /// أيقونة الكاميرا الأصلية من التصميم PNG بجودة 4x.
  static const cameraIcon = 'assets/images/camera.png';

  /// أيقونة استيراد الصورة الأصلية من التصميم PNG بجودة 4x.
  static const importImageIcon = 'assets/images/import_image.png';

  /// أيقونات كارت التفاصيل الأصلية من التصميم (SVG).
  static const keyDerivationIcon = 'assets/icons/key_derivation.svg';
  static const entropyIcon = 'assets/icons/entropy.svg';
  static const hexPreviewIcon = 'assets/icons/hex_preview.svg';
  static const downloadIcon = 'assets/icons/downloadicon.svg';
  static const encryptLockIcon = 'assets/icons/vector.svg';

  /// مسار أي صورة في مجلد الصور بالاسم.
  static String image(String fileName) => 'assets/images/$fileName';

  /// مسار أي أيقونة في مجلد الأيقونات بالاسم.
  static String icon(String fileName) => 'assets/icons/$fileName';
}
