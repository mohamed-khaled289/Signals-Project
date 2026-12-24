import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../models/encryption_result.dart';
import '../../models/imported_file.dart';
import '../../services/encryption_service.dart';

/// نتيجة أي محاولة من الشاشة الرئيسية.
///
/// [result] بيتحدد لما التشفير ينجح والشاشة تروح لشاشة
/// النتيجة، و[message] بيتحدد لما فيه حاجة تتقال للمستخدم.
class HomeActionOutcome {
  const HomeActionOutcome({this.result, this.message});

  /// نتيجة التشفير اللي شاشة النتيجة بتعرضها.
  final EncryptionResult? result;

  /// الرسالة اللي تتقال للمستخدم، لو فيه.
  final String? message;
}

/// حالة الشاشة الرئيسية كلها: التاب المفتوح، الملف المختار،
/// كلمة السر، ووقت الشغل.
///
/// الشاشة بتبني نفسها من الحالة دي بس، فملف الشاشة فضل
/// layout من غير أي منطق.
class HomeController extends ChangeNotifier {
  HomeController({int initialTab = encryptTab, ImportedFile? initialFile})
    : _tabIndex = initialTab,
      _pickedFile = initialFile;

  /// رقم تاب التشفير في [SegmentedTabBar].
  static const encryptTab = 0;

  /// رقم تاب فك التشفير في [SegmentedTabBar].
  static const decryptTab = 1;

  final EncryptionService _service = const EncryptionService();

  /// حقل كلمة السر، الشاشة بتحطه في [PasswordField] زي ما هو.
  final TextEditingController passwordController = TextEditingController();

  int _tabIndex;
  ImportedFile? _pickedFile;
  Uint8List? _restoredBytes;
  String? _restoredName;
  bool _isWorking = false;
  bool _decryptSucceeded = false;
  bool _disposed = false;

  /// التاب المفتوح حاليًا.
  int get tabIndex => _tabIndex;

  /// هل المستخدم في تاب التشفير؟
  bool get isEncrypt => _tabIndex == encryptTab;

  /// الملف اللي المستخدم اختاره، لو فيه.
  ImportedFile? get pickedFile => _pickedFile;

  /// الصورة اللي رجعت بعد فك تشفير ناجح، لو فيه.
  ///
  /// الصندوق بيعرضها بدل الحزمة، عشان المستخدم يشوف ناتج
  /// فك التشفير نفسه.
  Uint8List? get restoredBytes => _restoredBytes;

  /// اسم الصورة اللي رجعت بعد فك التشفير، بيتعرض تحت الصورة
  /// عشان يبقى واضح إن دي الصورة المستعادة مش الحزمة.
  String? get restoredName => _restoredName;

  /// هل فيه عملية شغالة دلوقتي؟
  bool get isWorking => _isWorking;

  /// هل فك التشفير نجح؟ بتظهر رسالة النجاح تحت الزر.
  bool get decryptSucceeded => _decryptSucceeded;

  /// هل فيه ملف وكلمة سر جاهزين للتنفيذ؟
  bool get isReady => _pickedFile != null && passwordController.text.isNotEmpty;

  /// تحويل نفس الشاشة للتاب التاني والملف ده محمّل فيه.
  ///
  /// بتتنده لما شاشة النتيجة تقفل وهي راجّعة التاب والملف، فمفيش
  /// route جديد بيتفتح ومفيش شاشة زيادة في الـ stack.
  void continueWith({required bool decrypt, required ImportedFile file}) {
    _tabIndex = decrypt ? decryptTab : encryptTab;
    _pickedFile = file;
    _restoredBytes = null;
    _restoredName = null;
    _decryptSucceeded = false;
    passwordController.clear();
    _notify();
  }

  /// التبديل بين تاب التشفير وفك التشفير.
  void changeTab(int index) {
    if (index == _tabIndex) return;

    _tabIndex = index;
    _pickedFile = null;
    _restoredBytes = null;
    _restoredName = null;
    _decryptSucceeded = false;
    passwordController.clear();
    _notify();
  }

  /// اختيار ملف من الجهاز: صور في تاب التشفير، وأي ملف
  /// (الحزمة المشفّرة) في تاب فك التشفير.
  Future<HomeActionOutcome> pickFile() async {
    final encrypting = isEncrypt;

    final PlatformFile? picked;
    try {
      picked = await FilePicker.pickFile(
        dialogTitle: encrypting
            ? 'Choose a photo'
            : 'Choose an encrypted package',
        type: encrypting ? FileType.image : FileType.any,
      );
    } catch (error) {
      debugPrint('ChiperPix: could not open the file picker: $error');
      return const HomeActionOutcome(
        message: 'Could not open your files. Please try again.',
      );
    }

    // المستخدم قفل نافذة الاختيار من غير ما يختار حاجة.
    if (picked == null) return const HomeActionOutcome();

    final Uint8List bytes;
    try {
      bytes = await picked.readAsBytes();
    } catch (error) {
      debugPrint('ChiperPix: could not read the file: $error');
      return const HomeActionOutcome(
        message: 'Could not read this file. Choose it again.',
      );
    }
    return _acceptFile(ImportedFile(name: picked.name, bytes: bytes));
  }

  /// التقاط صورة بالكاميرا لتاب التشفير.
  Future<HomeActionOutcome> takePhoto() async {
    final XFile? photo;
    try {
      photo = await ImagePicker().pickImage(source: ImageSource.camera);
    } catch (error) {
      debugPrint('ChiperPix: could not open the camera: $error');
      return const HomeActionOutcome(
        message: 'Could not open the camera. Please try again.',
      );
    }
    if (photo == null) return const HomeActionOutcome();
    final bytes = await photo.readAsBytes();
    return _acceptFile(ImportedFile(name: photo.name, bytes: bytes));
  }

  /// قبول ملف اتقرأ من أي مصدر: بيتحط في الصندوق والحالة بتتصفّر.
  HomeActionOutcome _acceptFile(ImportedFile file) {
    if (file.bytes.isEmpty) {
      return const HomeActionOutcome(
        message: 'This file is empty. Choose another file.',
      );
    }

    _pickedFile = file;
    _restoredBytes = null;
    _restoredName = null;
    _decryptSucceeded = false;
    _notify();

    return const HomeActionOutcome();
  }

  /// تشفير الملف المختار أو فك تشفيره.
  ///
  /// لو التشفير نجح بترجع النتيجة في [HomeActionOutcome.result]،
  /// ولو فك التشفير نجح بتظهر رسالة النجاح وبترجع من غير نتيجة.
  Future<HomeActionOutcome> submit() async {
    final file = _pickedFile;
    if (file == null) {
      return const HomeActionOutcome(message: 'Choose a file first.');
    }

    final password = passwordController.text;
    if (password.isEmpty) {
      return const HomeActionOutcome(message: 'Enter the password first.');
    }

    final encrypting = isEncrypt;
    _isWorking = true;
    _decryptSucceeded = false;
    _notify();

    try {
      final result = encrypting
          ? await _service.encryptImage(file: file, password: password)
          : await _service.decryptPackage(file: file, password: password);

      _isWorking = false;

      if (!result.isSuccess) {
        _notify();
        return HomeActionOutcome(message: result.error);
      }

      if (!encrypting) {
        _restoredBytes = result.payload;
        _restoredName = EncryptionService.restoredNameFor(file.name);
        _decryptSucceeded = true;
      }
      _notify();
      return HomeActionOutcome(result: result);
    } catch (error) {
      debugPrint('ChiperPix: the operation failed: $error');
      _isWorking = false;
      _notify();
      return const HomeActionOutcome(
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  /// حفظ الصورة المستعادة بعد فك تشفير ناجح.
  Future<HomeActionOutcome> saveRestoredImage() async {
    final bytes = _restoredBytes;
    if (bytes == null) {
      return const HomeActionOutcome(message: 'Decrypt an image first.');
    }
    try {
      final saved = await FilePicker.saveFile(
        fileName: _restoredName ?? 'decrypted_image',
        bytes: bytes,
        dialogTitle: 'Download Image',
      );
      if (saved == null) return const HomeActionOutcome();
      return const HomeActionOutcome(message: 'File saved successfully.');
    } on UnsupportedError {
      return const HomeActionOutcome(
        message: 'Saving files is not supported on this device.',
      );
    } catch (error) {
      debugPrint('ChiperPix: saving the image failed: $error');
      return const HomeActionOutcome(
        message: 'Could not save the file. Try another location.',
      );
    }
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    passwordController.dispose();
    super.dispose();
  }
}
