/// المدد الزمنية المستخدمة في الحركة والانتقالات.
abstract final class AppDurations {
  /// مدة أي حركة صغيرة (ظهور، تبديل حالة).
  static const short = Duration(milliseconds: 200);

  /// مدة الانتقال بين الشاشات.
  static const medium = Duration(milliseconds: 350);

  /// مدة شاشة البداية قبل ما تروح للشاشة الرئيسية.
  static const splash = Duration(seconds: 3);
}
