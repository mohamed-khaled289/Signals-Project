import 'dart:async';

/// تشغيل عملية async جاية من زر من غير ما خطأها يضيع.
///
/// الزر بيستنى `VoidCallback`، فلو ادّيناه دالة async على
/// طول، الـ Future بتاعها بيترمي وأي خطأ بعد أول `await`
/// بيطلع uncaught. هنا بنمسك الخطأ، سواء طلع فورًا أو بعد
/// انتظار، ونسلّمه لـ [onError] بالـ stack كامل عشان الشاشة
/// تسجّله وتوري المستخدم رسالة.
void runGuarded(
  Future<void> Function() action, {
  required void Function(Object error, StackTrace stack) onError,
}) {
  unawaited(Future<void>.sync(action).then((_) {}, onError: onError));
}
