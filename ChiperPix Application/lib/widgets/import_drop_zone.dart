import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/core.dart';
import '../models/imported_file.dart';
import '../services/encrypted_png.dart';
import '../services/file_signature.dart';

/// الصندوق المتقطع اللي المستخدم بيدوس عليه عشان يختار ملف.
///
/// لو مفيش ملف مختار بيعرض أيقونة وعنوان وسطر صغير.
///
/// ولو فيه ملف، الصندوق بيعرض الملف نفسه بدل الأيقونة:
/// - صورة مختارة (تاب التشفير): الصورة نفسها.
/// - حزمة `.cpx` مشفّرة (تاب فك التشفير): صورة الضوضاء الحقيقية المحفوظة PNG
///   عشان المستخدم يشوف إنها مشفّرة فعلًا.
/// - صورة رجعت بعد فك تشفير ناجح ([restoredBytes]): الصورة
///   المستعادة، مش الحزمة.
///
/// الاسم والحجم بيفضلوا تحت المعاينة في كل الحالات، وأي ملف
/// تاني مش صورة ومش حزمة بيفضل بالأيقونة زي الأول.
class ImportDropZone extends StatelessWidget {
  const ImportDropZone({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.emptyMark,
    this.selectedFile,
    this.restoredBytes,
    this.restoredName,
    this.subtitleStyle,
    super.key,
  });

  /// العنوان الكبير جوه الصندوق.
  final String title;

  /// السطر الصغير تحت العنوان.
  final String subtitle;

  /// بيتنده لما المستخدم يدوس على الصندوق.
  final VoidCallback onTap;

  /// العلامة اللي بتتعرض في الصندوق وهو فاضي، زي ما هي في التصميم.
  final Widget? emptyMark;

  /// الملف اللي اتاختار، لو فيه.
  final ImportedFile? selectedFile;

  /// الصورة اللي رجعت بعد فك تشفير ناجح، لو فيه.
  ///
  /// بتتعرض بدل الحزمة عشان المستخدم يشوف ناتج فك التشفير.
  final Uint8List? restoredBytes;

  /// اسم الصورة المستعادة، بيتعرض تحتها بدل اسم الحزمة.
  final String? restoredName;

  /// نمط السطر الصغير، بيختلف بين تاب التشفير وفك التشفير.
  final TextStyle? subtitleStyle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: AppSpacing.dropZoneHeight,
        child: CustomPaint(
          painter: const _DashedBorderPainter(),
          child: _buildContent(),
        ),
      ),
    );
  }

  /// اللي بيتحط جوه الصندوق حسب الملف اللي معانا.
  Widget _buildContent() {
    final file = selectedFile;
    if (file == null) {
      // الصندوق فاضي: شعار التطبيق بدل الأيقونة، عشان الشعار
      // الجديد يبقى ظاهر في مكان اختيار الصورة نفسه.
      return _ImportPrompt(
        title: title,
        subtitle: subtitle,
        showMark: true,
        emptyMark: emptyMark,
        subtitleStyle: subtitleStyle,
      );
    }

    final subtitleLine = '${file.sizeLabel} - tap to change';

    final restored = restoredBytes;
    if (restored != null && FileSignature.isImage(restored)) {
      return _FilePreview(
        name: restoredName ?? file.name,
        subtitle: 'Decrypted - tap to change',
        preview: _MemoryImage(bytes: restored),
      );
    }

    // الحزمة صورة ضوضاء حقيقية محفوظة PNG، فبنعرضها زي ما هي.
    // عشان المستخدم يشوف إنها مشفّرة فعلًا.
    if (EncryptedPng.looksLikePng(file.bytes) &&
        EncryptedPng.decode(file.bytes) != null) {
      return _FilePreview(
        name: file.name,
        subtitle: subtitleLine,
        preview: SizedBox.expand(
          child: Image.memory(
            file.bytes,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.none,
            gaplessPlayback: true,
          ),
        ),
      );
    }

    if (FileSignature.isImage(file.bytes)) {
      return _FilePreview(
        name: file.name,
        subtitle: subtitleLine,
        preview: _MemoryImage(bytes: file.bytes),
      );
    }

    // حزمة قديمة من غير صورة، فالمعاينة سطح فاضي بس.
    if (FileSignature.isChiperPixPackage(file.bytes)) {
      return _FilePreview(
        name: file.name,
        subtitle: subtitleLine,
        preview: const ColoredBox(color: AppColors.surfaceDeep),
      );
    }

    return _ImportPrompt(title: file.name, subtitle: subtitleLine);
  }
}

/// محتوى الصندوق وهو فاضي أو فيه ملف مش صورة ومش حزمة:
/// أيقونة واسم وسطر صغير.
class _ImportPrompt extends StatelessWidget {
  const _ImportPrompt({
    required this.title,
    required this.subtitle,
    this.showMark = false,
    this.emptyMark,
    this.subtitleStyle,
  });

  /// هل نعرض علامة التصميم؟ صح لما الصندوق فاضي، وغلط لما
  /// فيه ملف مش صورة ومش حزمة (بنعرض الأيقونة وقتها).
  final bool showMark;

  /// علامة الصندوق وهو فاضي، وبتتبعت من الشاشة حسب التاب.
  final Widget? emptyMark;

  final TextStyle? subtitleStyle;

  /// اسم الملف لو فيه، أو عنوان الصندوق لو مفيش.
  final String title;

  /// السطر الصغير تحت الاسم.
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.dropZoneContentPadding,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showMark)
              emptyMark ??
                  Image.asset(
                    AppAssets.importPlaceholder,
                    height: AppSpacing.dropZoneLogoHeight,
                  )
            else
              Icon(
                AppIcons.importImage,
                size: AppSpacing.dropZoneIconSize,
                color: AppColors.white,
              ),
            SizedBox(height: AppSpacing.dropZoneTitleTopGap),
            Text(
              title,
              style: AppTextStyles.dropZoneTitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: AppSpacing.dropZoneSubtitleTopGap),
            Text(
              subtitle,
              style: subtitleStyle ?? AppTextStyles.dropZoneSubtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// محتوى الصندوق لما فيه ملف بيتعرض: المعاينة فوق،
/// والاسم والحجم تحتها.
///
/// الارتفاع بيفضل [AppSpacing.dropZoneHeight] زي ما هو، فالمعاينة
/// بتاخد اللي فاضل بعد الاسم والحجم ([Expanded]) ومش بتزوّد
/// الصندوق ولا بكسل.
class _FilePreview extends StatelessWidget {
  const _FilePreview({
    required this.preview,
    required this.name,
    required this.subtitle,
  });

  /// المعاينة اللي بتتعرض جوه الصندوق.
  final Widget preview;

  /// اسم الملف.
  final String name;

  /// الحجم وسطر "دوس تغيّره".
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.dropZoneContentPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.dropZoneRadius),
              child: preview,
            ),
          ),
          SizedBox(height: AppSpacing.dropZoneSubtitleTopGap),
          Text(
            name,
            style: AppTextStyles.dropZoneTitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: AppSpacing.dropZoneSubtitleTopGap),
          Text(
            subtitle,
            style: AppTextStyles.dropZoneSubtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// صورة من بايتاتها، كاملة من غير قص ومن غير استرتش.
///
/// بتاخد أطول ضلع بيوصل للصندوق وبتكمّل الباقي بخلفية الصفحة،
/// فالصورة بتفضل بنسبها الأصلية مهما كان شكل الصندوق.
class _MemoryImage extends StatelessWidget {
  const _MemoryImage({required this.bytes});

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    // الصورة المختارة ممكن تكون ١٢ ميجابكسل، والصندوق بيعرضها
    // في حوالي ٣٠٠ بكسل. من غير حد للفك، المحرّك بيفك الصورة
    // بحجمها الكامل (حوالي ٤٨ ميجا في الذاكرة) وبعدين يصغّرها،
    // وده اللي بيخلي الصندوق يتقل بعد اختيار صورة كبيرة.
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final copiedBytes = stableImageBytes(bytes);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cacheWidth = width.isFinite && width > 0
            ? (width * pixelRatio).round()
            : null;

        return Image.memory(
          copiedBytes,
          fit: BoxFit.contain,
          width: double.infinity,
          cacheWidth: cacheWidth,
          gaplessPlayback: true,
          // لو البايتات طلعت مش صورة سليمة، منسيبش الصندوق فاضي.
          errorBuilder: (context, error, stackTrace) => Icon(
            AppIcons.importImage,
            size: AppSpacing.dropZoneIconSize,
            color: AppColors.white,
          ),
        );
      },
    );
  }
}

/// بيرسم حدود الصندوق متقطعة بزوايا مدوّرة.
///
/// كل المقاسات هنا بتتقرأ من AppSpacing وقت الرسم، فبتتحوّل
/// مع حجم الشاشة زي باقي الصندوق.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.dashedBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.dropZoneBorderWidth;

    final rect = Rect.fromLTWH(
      paint.strokeWidth / 2,
      paint.strokeWidth / 2,
      size.width - paint.strokeWidth,
      size.height - paint.strokeWidth,
    );

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(AppSpacing.dropZoneRadius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + AppSpacing.dropZoneDashLength;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0.0, metric.length)),
          paint,
        );
        distance = next + AppSpacing.dropZoneGapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => false;
}
