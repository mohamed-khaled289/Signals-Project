import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/core.dart';
import '../../helpers/safe_action.dart';
import '../../models/encryption_result.dart';
import 'home_controller.dart';
import '../../widgets/home_action_section.dart';
import '../../widgets/home_top_section.dart';

/// الشاشة الرئيسية (screen 6 و screen 7 في التصميم).
///
/// شاشة واحدة فيها تابين: تشفير صورة، وفك تشفير حزمة.
/// الشاشة هنا layout بس، والحالة كلها في [HomeController]،
/// والأجزاء الكبيرة ليها ملفاتها في widgets.
class HomeScreen extends StatefulWidget {
  const HomeScreen({this.arguments, super.key});

  /// لو الشاشة اتفتحت من شاشة النتيجة: التاب المطلوب، والملف
  /// اللي بيتحمّل معاه من غير ما المستخدم يختاره تاني.
  final HomeRouteArguments? arguments;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;

  /// هل الشاشة دي اتحوّلت من شاشة النتيجة؟
  ///
  /// لو آه، مفيش شاشة تحتها ترجع لها، فسهم الرجوع بيختفي من
  /// شريط العنوان في الحالة دي.
  bool _continuedFromResult = false;

  @override
  void initState() {
    super.initState();
    final arguments = widget.arguments;
    _controller = HomeController(
      initialTab: (arguments?.decrypt ?? false)
          ? HomeController.decryptTab
          : HomeController.encryptTab,
      initialFile: arguments?.file,
    );
    _continuedFromResult = arguments != null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final outcome = await _controller.pickFile();
    if (!mounted) return;

    final message = outcome.message;
    if (message != null) _showMessage(message);
  }

  Future<void> _takePhoto() async {
    final outcome = await _controller.takePhoto();
    if (!mounted) return;
    final message = outcome.message;
    if (message != null) _showMessage(message);
  }

  Future<void> _saveRestored() async {
    final outcome = await _controller.saveRestoredImage();
    if (!mounted) return;
    final message = outcome.message;
    if (message != null) _showMessage(message);
  }

  /// تبديل التاب بيدوي، والحالة اللي جاية من شاشة النتيجة
  /// بتخلص مع أول تبديل.
  void _changeTab(int index) {
    if (_continuedFromResult) setState(() => _continuedFromResult = false);
    _controller.changeTab(index);
  }

  Future<void> _submit() async {
    // بنقفل الكيبورد بس لما فيه حاجة هتتنفذ فعلًا.
    if (_controller.isReady) FocusScope.of(context).unfocus();

    final outcome = await _controller.submit();
    if (!mounted) return;

    final message = outcome.message;
    if (message != null) _showMessage(message);

    final result = outcome.result;
    if (result == null) return;

    // شاشة النتيجة بتقفل وهي راجّعة التاب والملف، فبنغيّر حالة
    // الشاشة دي نفسها بدل ما نفتح شاشة جديدة فوقها.
    final next = await Navigator.of(context).pushNamed<HomeRouteArguments>(
      AppRoutes.result,
      arguments: ResultRouteArguments(
        result: result,
        mode: _controller.isEncrypt
            ? EncryptionMode.encrypt
            : EncryptionMode.decrypt,
      ),
    );
    if (!mounted || next == null) return;

    setState(() => _continuedFromResult = true);
    _controller.continueWith(decrypt: next.decrypt, file: next.file);
  }

  /// أي عملية async بتيجي من زر بتمشي من هنا: الخطأ بيتسجل
  /// كامل وبنتكلم للمستخدم، بدل ما يطلع uncaught في الكونسول.
  void _run(Future<void> Function() action) {
    runGuarded(
      action,
      onError: (error, stack) {
        debugPrint('ChiperPix: the action failed: $error\n$stack');
        if (mounted) _showMessage('Something went wrong. Please try again.');
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              // على الشاشات العريضة بنحط المحتوى في النص بعرض
              // أقصى، وعلى الموبايل بنستخدم حشوة الصفحة العادية.
              final horizontalPadding = math.max(
                AppSpacing.pageHorizontal,
                (constraints.maxWidth - AppSpacing.maxContentWidth) / 2,
              );

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HomeTopSection(
                          isEncrypt: _controller.isEncrypt,
                          tabIndex: _controller.tabIndex,
                          onTabChanged: _changeTab,
                          pickedFile: _controller.pickedFile,
                          restoredBytes: _controller.restoredBytes,
                          restoredName: _controller.restoredName,
                          onPickFile: () => _run(_pickFile),
                          onTakePhoto: () => _run(_takePhoto),
                        ),
                        HomeActionSection(
                          isEncrypt: _controller.isEncrypt,
                          passwordController: _controller.passwordController,
                          isWorking: _controller.isWorking,
                          showSuccess: _controller.decryptSucceeded,
                          onSubmit: () => _run(_submit),
                          onSave: () => _run(_saveRestored),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
