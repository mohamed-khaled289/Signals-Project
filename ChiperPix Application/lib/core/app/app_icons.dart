import 'package:flutter/material.dart';

/// الأيقونات المستخدمة في الشاشات.
///
/// مفيش أيقونات متجهة في المشروع، فكلها من أيقونات Material
/// اللي بتيجي مع فلاتر نفسه، ومكتوبة بالاسم هنا عشان
/// تتغيّر من مكان واحد.
abstract final class AppIcons {
  static const back = Icons.arrow_back_ios_new;
  static const importImage = Icons.add_photo_alternate_outlined;
  static const lock = Icons.lock_outline;
  static const lockFilled = Icons.lock;
  static const showPassword = Icons.visibility_outlined;
  static const hidePassword = Icons.visibility_off_outlined;
  static const check = Icons.check;
  static const download = Icons.download_rounded;

  // أيقونات صفوف كارت التفاصيل.
  static const algorithm = Icons.shield_outlined;
  static const keyDerivation = Icons.vpn_key_outlined;
  static const entropy = Icons.fingerprint;
  static const hexPreview = Icons.data_object;
}
