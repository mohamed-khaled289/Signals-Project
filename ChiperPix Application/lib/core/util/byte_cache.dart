import 'dart:typed_data';

/// نسخة ثابتة من بايتات صورة، بتتعمل مرة واحدة لكل ملف.
///
/// [Image.memory] بيعرف الصورة من نفس كائن البايتات، فلو عملنا
/// نسخة جديدة كل مرة الودجت يتبني فيها، الصورة بتتفك من الأول
/// كل مرة، وكمان بنعمل نسخة كاملة من الملف في كل build.
/// النسخة دي بتتعمل مرة واحدة وبتفضل مربوطة بالبايتات الأصلية.
///
/// وبنبعت للمحرّك نسخة (مش نفس البايتات الأصلية) عشان البايتات
/// الأصلية تفضل سليمة لفك التشفير على الويب.
final Expando<Uint8List> _stableCopies = Expando<Uint8List>();

Uint8List stableImageBytes(Uint8List bytes) =>
    _stableCopies[bytes] ??= Uint8List.fromList(bytes);
