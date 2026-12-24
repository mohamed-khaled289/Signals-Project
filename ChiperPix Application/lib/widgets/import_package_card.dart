import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/core.dart';
import '../models/imported_file.dart';

/// كارت Import Encrypted Package من screen 7.
class ImportPackageCard extends StatelessWidget {
  const ImportPackageCard({
    required this.onImport,
    this.selectedFile,
    this.restoredBytes,
    this.restoredName,
    super.key,
  });

  final VoidCallback onImport;
  final ImportedFile? selectedFile;
  final Uint8List? restoredBytes;
  final String? restoredName;

  @override
  Widget build(BuildContext context) {
    final file = selectedFile;
    final restored = restoredBytes;
    return Container(
      height: AppSpacing.addImageCardHeight,
      padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.tabInactive.withValues(alpha: 0.5725),
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppSpacing.addImageCardRadius),
      ),
      child: GestureDetector(
        onTap: onImport,
        behavior: HitTestBehavior.opaque,
        child: file != null && restored == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: Image.memory(
                        file.bytes,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (context, error, stack) =>
                            const Icon(Icons.lock, color: AppColors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 9.h),
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  const Text(
                    'Tap to change',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: Color(0xffD6D6D6),
                    ),
                  ),
                ],
              )
            : restored != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: Image.memory(restored, fit: BoxFit.contain),
                    ),
                  ),
                  SizedBox(height: 9.h),
                  Text(
                    restoredName ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  const Text(
                    'Tap to change',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: Color(0xffD6D6D6),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  // const Text(
                  //   'Import Encrypted Package',
                  //   style: TextStyle(
                  //     fontFamily: 'Inter',
                  //     fontSize: 16,
                  //     fontWeight: FontWeight.w700,
                  //     color: AppColors.white,
                  //     height: 24 / 16,
                  //   ),
                  // ),
                  // SizedBox(height: 14.h),
                  Expanded(
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 15.h),
                        Image.asset(
                          AppAssets.importImageIcon,
                          width: AppSpacing.addImageIconSizefordecryption,
                          height: AppSpacing.addImageIconSizefordecryption,
                        ),
                        SizedBox(height: 17.h),
                        Text(
                          file == null ? 'import encrypted package' : file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                            height: 24 / 16,
                          ),
                        ),
                        SizedBox(height: 45.h),

                        Text(
                          'Choose Your Encrypted File image',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Inter',
                            fontSize: 10.sp,
                            color: const Color(0xffD6D6D6),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
