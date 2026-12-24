import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/core.dart';
import '../models/imported_file.dart';
import 'add_image_card.dart';
import 'import_package_card.dart';
import 'screen_header.dart';
import 'segmented_tab_bar.dart';

/// الجزء العلوي من الشاشة الرئيسية: العنوان، التابين،
/// وصندوق اختيار الملف.
class HomeTopSection extends StatelessWidget {
  const HomeTopSection({
    required this.isEncrypt,
    required this.tabIndex,
    required this.onTabChanged,
    required this.pickedFile,
    required this.onPickFile,
    required this.onTakePhoto,
    this.restoredBytes,
    this.restoredName,
    super.key,
  });

  /// هل التاب المفتوح هو تاب التشفير؟
  final bool isEncrypt;

  /// رقم التاب المفتوح.
  final int tabIndex;

  /// بيتنده وقت ما المستخدم يبدّل التاب.
  final ValueChanged<int> onTabChanged;

  /// الملف اللي المستخدم اختاره، لو فيه.
  final ImportedFile? pickedFile;

  /// الصورة اللي رجعت بعد فك تشفير ناجح، لو فيه.
  final Uint8List? restoredBytes;

  /// اسم الصورة المستعادة.
  final String? restoredName;

  /// بيتنده وقت ما المستخدم يدوس على صندوق الملف.
  final VoidCallback onPickFile;

  /// بيتنده وقت ما المستخدم يختار التصوير بالكاميرا.
  final VoidCallback onTakePhoto;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: AppSpacing.headerTop),
        ScreenHeader(
          title: isEncrypt ? 'Encrypt Image' : 'Decrypt Image',
          showBack: false,
        ),
        SizedBox(height: AppSpacing.tabBarTop),
        SegmentedTabBar(
          labels: const ['Encrypt', 'Decrypt'],
          selectedIndex: tabIndex,
          onChanged: onTabChanged,
        ),
        SizedBox(height: AppSpacing.dropZoneTop),
        if (isEncrypt)
          AddImageCard(
            selectedFile: pickedFile,
            onTakePhoto: onTakePhoto,
            onImport: onPickFile,
          )
        else
          ImportPackageCard(
            selectedFile: pickedFile,
            restoredBytes: restoredBytes,
            restoredName: restoredName,
            onImport: onPickFile,
          ),
      ],
    );
  }
}
