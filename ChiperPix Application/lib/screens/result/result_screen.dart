import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/core.dart';
import '../../helpers/safe_action.dart';
import '../../models/encryption_result.dart';
import '../../models/imported_file.dart';
import '../../services/encrypted_png.dart';
import '../../services/file_signature.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/primary_gradient_button.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/success_badge.dart';

/// شاشة النتيجة (screen 9 في التصميم).
///
/// بتعرض الصورة المشفّرة (صورة الضوضاء الحقيقية المحفوظة PNG من الملف
/// المشفّر نفسه)، وعلامة النجاح، والعنوان الأخضر، وكارت فيه تفاصيل
/// العملية، وزرار التحميل.
///
/// نفس الشاشة بتشتغل للاتنين: ناتج التشفير وناتج فك
/// التشفير، والفرق في الكلام بس.
class ResultScreen extends StatelessWidget {
  const ResultScreen({required this.result, required this.mode, super.key});

  final EncryptionResult result;
  final EncryptionMode mode;

  bool get _isEncrypt => mode.isEncrypt;

  String get _title => _isEncrypt
      ? 'Image Encrypted Successfully!'
      : 'Image Decrypted Successfully!';

  String get _subtitle => _isEncrypt
      ? 'Your image is now secure.'
      : 'Your original image is ready.';

  String get _downloadLabel =>
      _isEncrypt ? 'Download Encrypted Package' : 'Download Image';

  /// اسم الملف اللي بيتحفظ، ومعه نوعه لو معروف.
  String get _fileName =>
      result.fileName.isEmpty ? 'chiperpix_package.cpx' : result.fileName;

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: _isEncrypt
                        ? AppSpacing.encryptionResultHeaderTop
                        : AppSpacing.decryptionResultHeaderTop,
                  ),
                  ScreenHeader(
                    title: _isEncrypt
                        ? 'Encryption Result'
                        : 'Decryption Result',
                  ),
                  SizedBox(
                    height: _isEncrypt
                        ? AppSpacing.encryptionResultImageTop
                        : AppSpacing.decryptionResultImageTop,
                  ),
                  _buildNoisePreview(context),
                  _buildStatusText(),
                  if (_isEncrypt) ...[
                    SizedBox(height: AppSpacing.detailCardTop),
                    _buildDetailCard(),
                    SizedBox(height: AppSpacing.detailCardTop),
                    _buildContinueButton(context),
                    SizedBox(height: AppSpacing.resultSubtitleTopGap),
                  ] else
                    const Spacer(),
                  _buildDownloadButton(context),
                  SizedBox(height: AppSpacing.bottomSafeGap),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// صورة النتيجة، ومقاسها بيختلف بين التشفير وفك التشفير.
  Widget _buildNoisePreview(BuildContext context) {
    final radius = BorderRadius.circular(
      _isEncrypt
          ? AppSpacing.encryptionResultImageRadius
          : AppSpacing.decryptionResultImageRadius,
    );

    return Center(
      child: Container(
        width: _isEncrypt
            ? double.infinity
            : AppSpacing.decryptionResultImageWidth,
        height: _isEncrypt
            ? AppSpacing.encryptionResultImageHeight
            : AppSpacing.decryptionResultImageHeight,
        margin: _isEncrypt
            ? const EdgeInsets.symmetric(horizontal: 17.5)
            : EdgeInsets.zero,
        foregroundDecoration: _isEncrypt
            ? null
            : BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: const Color(0xFF383838)),
              ),
        child: ClipRRect(
          borderRadius: radius,
          child: _buildPreviewContent(context),
        ),
      ),
    );
  }

  /// اللي بيتعرض في مكان الصورة.
  ///
  /// في التشفير: صورة PNG اللي فيها الحزمة المشفّرة الحقيقية
  /// ([EncryptionResult.payload])، فالناس بتشوف اللي هيتحفظ فعلًا.
  ///
  /// وفي فك التشفير: الصورة اللي رجعت بعد فك التشفير.
  ///
  /// ولو الناتج مش صورة (حزمة قديمة أو نتيجة فاشلة) بنعرض سطح
  /// فاضي بس.
  Widget _buildPreviewContent(BuildContext context) {
    final payload = result.payload;

    // الحزمة المشفّرة صورة ضوضاء حقيقية محفوظة PNG، فبنعرضها
    // زي ما هي بالظبط، اللي هيتحفظ فعلًا.
    final isPackage =
        EncryptedPng.looksLikePng(payload) &&
        EncryptedPng.decode(payload) != null;
    if (isPackage) {
      return SizedBox.expand(
        child: Image.memory(
          payload,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.none,
          gaplessPlayback: true,
        ),
      );
    }

    if (FileSignature.isImage(payload)) {
      // الصورة كاملة بنسبها الأصلية، وأي فراغ حواليها بيفضل
      // بلون إطار الصورة بدل ما تتقص من الجناب.
      //
      // وبنفكها بعرض الصندوق بس (× كثافة الشاشة) بدل ما نفكها
      // بحجمها الكامل ونصغّرها بعدين.
      final pixelRatio = MediaQuery.of(context).devicePixelRatio;
      final copiedBytes = stableImageBytes(payload);

      return ColoredBox(
        color: AppColors.surfaceDeep,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Image.memory(
              copiedBytes,
              fit: BoxFit.contain,
              cacheWidth: width.isFinite && width > 0
                  ? (width * pixelRatio).round()
                  : null,
              gaplessPlayback: true,
            );
          },
        ),
      );
    }

    return const ColoredBox(color: AppColors.surfaceDeep);
  }

  Widget _buildStatusText() {
    return Column(
      children: [
        SizedBox(height: AppSpacing.resultTitleTopGap),
        Text(
          _title,
          style: AppTextStyles.resultTitle,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.resultSubtitleTopGap),
        Text(
          _subtitle,
          style: AppTextStyles.resultSubtitle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDetailCard() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.detailCardPadding,
        vertical: AppSpacing.detailCardVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5725),
        borderRadius: BorderRadius.circular(AppSpacing.detailCardRadius),
        border: Border.all(
          color: AppColors.cardBorder.withValues(alpha: 0.7333),
        ),
      ),
      child: Column(
        children: [
          DetailRow(
            icon: AppIcons.algorithm,
            label: 'Algorithm',
            value: result.algorithm,
          ),
          DetailRow(
            svgAsset: AppAssets.keyDerivationIcon,
            label: 'Key Derivation',
            value: result.keyDerivation,
          ),
          DetailRow(
            svgAsset: AppAssets.entropyIcon,
            label: 'Entropy',
            value: result.entropyLabel,
          ),
          DetailRow(
            svgAsset: AppAssets.hexPreviewIcon,
            label: 'Hex Preview',
            value: result.hexPreviewLabel,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton(BuildContext context) {
    return PrimaryGradientButton(
      label: _downloadLabel,
      svgIcon: AppAssets.downloadIcon,
      gradient: AppColors.downloadGradient,
      height: AppSpacing.downloadButtonHeight,
      radius: AppSpacing.downloadButtonRadius,
      minWidth: 0,
      textStyle: AppTextStyles.downloadButton,
      onPressed: () => _runDownload(context),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return PrimaryGradientButton(
      label: _isEncrypt ? 'Decrypt This Image' : 'Encrypt This Image',
      svgIcon: AppAssets.encryptLockIcon,
      gradient: AppColors.actionButtonGradient,
      height: AppSpacing.downloadButtonHeight,
      radius: AppSpacing.downloadButtonRadius,
      minWidth: 0,
      textStyle: AppTextStyles.downloadButton,
      onPressed: () => _continueWithFile(context),
    );
  }

  void _continueWithFile(BuildContext context) {
    Navigator.of(context).pop(
      HomeRouteArguments(
        decrypt: _isEncrypt,
        file: ImportedFile(name: _fileName, bytes: result.payload),
      ),
    );
  }

  /// حفظ الملف, وأي خطأ بيطلع من غير ما يبقى uncaught: بيتسجل
  /// كامل والمستخدم بيشوف رسالة.
  void _runDownload(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    runGuarded(
      () => _download(context),
      onError: (error, stack) {
        debugPrint('ChiperPix: saving the file failed: $error\n$stack');
        _showMessage(
          messenger,
          'Could not save the file. Try another location.',
        );
      },
    );
  }

  /// حفظ الملف الناتج على الجهاز.
  ///
  /// [FilePicker.saveFile] بيفتح نافذة الحفظ على الموبايل والديسكتوب،
  /// وبيبدأ تنزيل في المتصفح على الويب، فالطريقة واحدة على كل
  /// المنصات. لو المنصة مش بتدعم الحفظ بنقول للمستخدم كده بصراحة
  /// بدل ما نفشل من غير سبب واضح.
  Future<void> _download(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final saved = await FilePicker.saveFile(
        fileName: _fileName,
        bytes: result.payload,
        mimeType: _mimeType,
        dialogTitle: _downloadLabel,
      );

      // المستخدم قفل نافذة الحفظ من غير ما يختار مكان.
      if (saved == null) return;

      _showMessage(messenger, 'File saved successfully.');
    } on UnsupportedError {
      _showMessage(messenger, 'Saving files is not supported on this device.');
    } catch (error) {
      debugPrint('ChiperPix: saving the file failed: $error');
      _showMessage(messenger, 'Could not save the file. Try another location.');
    }
  }

  /// نوع الملف من امتداده، عشان نظام التشغيل يفتحه صح.
  String get _mimeType {
    if (_isEncrypt) return 'application/octet-stream';

    final name = _fileName.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.gif')) return 'image/gif';
    if (name.endsWith('.webp')) return 'image/webp';
    if (name.endsWith('.heic')) return 'image/heic';
    if (name.endsWith('.bmp')) return 'image/bmp';

    return 'application/octet-stream';
  }

  void _showMessage(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }
}
