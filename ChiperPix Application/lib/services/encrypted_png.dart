import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as image_lib;

/// الحزمة المشفّرة في صورة PNG ضوضاء حقيقية.
///
/// بايتات الحزمة نفسها بتتحط في قنوات RGB بتاعة البكسلات،
/// فاللي شايفه المستخدم هو النص المشفّر فعلًا، مش صورة ضوضاء
/// مرسومة للعرض بس. فك التشفير بيقرا البكسلات بنفس الترتيب
/// ويرجّع الحزمة بايت بايت.
///
/// الصورة لازم تتبعت كملف/مستند من غير ضغط أو تغيير مقاس:
/// أي تعديل في البكسلات بيبوّظ الحزمة، والـ tag بتاع AES-GCM
/// هيرفض فك التشفير. الملفات القديمة اللي الحزمة كانت فيها
/// جوه chunk خاص لسه بتتفتح للتوافق.
abstract final class EncryptedPng {
  /// أول أربع بايتات في بيانات الحزمة: "CPXP".
  static const magic = <int>[0x43, 0x50, 0x58, 0x50];

  /// إصدار شكل العلبة.
  static const version = 1;

  /// ماجيك (4) + إصدار (1) + طول الحزمة (4).
  static const headerLength = 4 + 1 + 4;

  /// اسم الـ chunk اللي شايل الحزمة.
  ///
  /// الحروف بمعناها في مواصفة PNG: الأول صغير = chunk إضافي
  /// أي عارض صور بيتجاهله، والتاني صغير = اسم خاص بالتطبيق،
  /// والتالت كبير = البت المحجوز لازم يبقى صفر (لو صغير سكيا
  /// بيرفض الصورة كلها)، والرابع كبير = آمن لو حد نسخ الصورة.
  static const chunkType = 'cpXP';

  /// أول ثمانية بايتات أي ملف PNG.
  static const _pngSignature = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ];

  /// هل البايتات دي ملف PNG؟
  static bool looksLikePng(Uint8List bytes) {
    if (bytes.length < _pngSignature.length) return false;
    for (var index = 0; index < _pngSignature.length; index++) {
      if (bytes[index] != _pngSignature[index]) return false;
    }
    return true;
  }

  /// بيحوّل حزمة مشفّرة لصورة PNG بكسلاتها هي بايتات الحزمة.
  ///
  /// كل بكسل شايل 3 بايتات في قنوات RGB، والصورة بتتقرب
  /// لمربع على قد حجم الحزمة. آخر بكسلات ممكن يكون فيها
  /// padding أصفار، وطول الحزمة الحقيقي مكتوب في الهيدر.
  /// نفس الحزمة بتطلع نفس الملف بالظبط، فمفيش عشوائية هنا.
  static Uint8List encode(Uint8List package) {
    final payload = Uint8List(headerLength + package.length);
    payload.setRange(0, magic.length, magic);
    payload[magic.length] = version;
    ByteData.sublistView(
      payload,
    ).setUint32(magic.length + 1, package.length, Endian.big);
    payload.setRange(headerLength, payload.length, package);

    const channels = 3;
    final pixelCount = (payload.length / channels).ceil();
    final width = math.sqrt(pixelCount).ceil();
    final height = (pixelCount / width).ceil();

    // كل صف في PNG بيبدأ ببايت الفلتر. بنستخدم فلتر 0
    // (None) عشان البكسلات تفضل هي البايتات نفسها من غير
    // أي تحويل، والقراءة تبقى مباشرة على كل المنصات.
    final rowLength = 1 + width * channels;
    final scanlines = Uint8List(height * rowLength);
    for (var y = 0; y < height; y++) {
      final rowStart = y * rowLength;
      final payloadStart = y * width * channels;
      final remaining = payload.length - payloadStart;
      if (remaining <= 0) break;
      scanlines.setRange(
        rowStart + 1,
        rowStart + 1 + math.min(remaining, width * channels),
        payload,
        payloadStart,
      );
    }

    final ihdr = Uint8List(13);
    ByteData.sublistView(ihdr)
      ..setUint32(0, width, Endian.big)
      ..setUint32(4, height, Endian.big)
      ..setUint8(8, 8) // عمق اللون
      ..setUint8(9, 2) // RGB
      ..setUint8(10, 0) // ضغط
      ..setUint8(11, 0) // فلتر
      ..setUint8(12, 0); // بدون interlace

    final builder = BytesBuilder(copy: false)
      ..add(_pngSignature)
      ..add(_chunk('IHDR', ihdr))
      ..add(_chunk('IDAT', _storedZlib(scanlines)))
      ..add(_chunk('IEND', const <int>[]));

    return builder.takeBytes();
  }

  /// بيرجّع الحزمة اللي جوه صورة PNG، أو `null` لو الصورة مش
  /// علبة ChiperPix سليمة.
  ///
  /// النتيجة بتتخزن مربوطة بنفس كائن البايتات: الصندوق وشاشة
  /// النتيجة بينادوا الدالة دي جوه `build`، وقراءة العلبة
  /// بتمشي على الملف كله (CRC) فكانت بتتعاد مع كل إعادة بناء.
  static Uint8List? decode(Uint8List pngBytes) {
    final cached = _decodeCache[pngBytes];
    if (cached != null) return cached.package;

    final package = _decodeUncached(pngBytes);
    _decodeCache[pngBytes] = _DecodedPackage(package);
    return package;
  }

  /// عدد مرات القراءة الفعلية (من غير الكاش)، للتيستات بس.
  static int debugDecodeCount = 0;

  /// كاش نتيجة [decode] لكل كائن بايتات.
  static final Expando<_DecodedPackage> _decodeCache =
      Expando<_DecodedPackage>();

  static Uint8List? _decodeUncached(Uint8List pngBytes) {
    debugDecodeCount++;
    if (!looksLikePng(pngBytes)) return null;

    final fromChunk = _decodeFromChunk(pngBytes);
    if (fromChunk != null) return fromChunk;

    // الشكل الحالي: الحزمة في بكسلات RGB، وبيانات الصورة
    // مكتوبة stored من غير ضغط، فبنقراها تحليل بايتات بس.
    final fromStoredPixels = _decodeFromStoredPixels(pngBytes);
    if (fromStoredPixels != null) return fromStoredPixels;

    // لو الصورة اتحفظت تاني بأداة تانية من غير ما البكسلات
    // تتغير، بنفك PNG بالمكتبة ونقرا نفس البكسلات.
    return _decodeFromPixels(pngBytes);
  }

  /// قراءة الحزمة من الـ chunk: تحليل بايتات خالص، من غير فك صورة.
  static Uint8List? _decodeFromChunk(Uint8List bytes) {
    var offset = _pngSignature.length;

    while (offset + 12 <= bytes.length) {
      final length = ByteData.sublistView(
        bytes,
        offset,
        offset + 4,
      ).getUint32(0, Endian.big);
      final dataStart = offset + 8;
      final dataEnd = dataStart + length;
      if (length > bytes.length || dataEnd + 4 > bytes.length) return null;

      final type = String.fromCharCodes(bytes, offset + 4, offset + 8);

      if (type == chunkType) {
        final storedCrc = ByteData.sublistView(
          bytes,
          dataEnd,
          dataEnd + 4,
        ).getUint32(0, Endian.big);
        if (_crc32(bytes, offset + 4, dataEnd) != storedCrc) return null;
        return _packageFromPayload(bytes, dataStart, dataEnd);
      }

      if (type == 'IEND') break;
      offset = dataEnd + 4;
    }

    return null;
  }

  /// قراءة الحزمة من بيانات الـ chunk نفسها.
  static Uint8List? _packageFromPayload(Uint8List bytes, int start, int end) {
    if (end - start < headerLength) return null;

    for (var index = 0; index < magic.length; index++) {
      if (bytes[start + index] != magic[index]) return null;
    }
    if (bytes[start + magic.length] != version) return null;

    final length = ByteData.sublistView(
      bytes,
      start + magic.length + 1,
      start + headerLength,
    ).getUint32(0, Endian.big);

    if (length == 0 || start + headerLength + length > end) return null;

    // عرض على نفس البايتات بدل نسخة جديدة: الحزمة ممكن تكون
    // ميجابايتات، والنسخة دي كانت بتتعمل مع كل قراءة.
    return Uint8List.sublistView(
      bytes,
      start + headerLength,
      start + headerLength + length,
    );
  }

  /// قراءة صورة الضوضاء اللي التطبيق نفسه بيكتبها.
  ///
  /// بيانات IDAT عندنا zlib stored blocks وفلتر كل صف 0،
  /// فمش محتاجين نفك ضغط ولا نعتمد على مكتبة صور. أي CRC
  /// غلط أو شكل مختلف بيرجع `null`، وبعدها بنجرب فك PNG
  /// بالمكتبة للملفات اللي اتحفظت تاني من غير تغيير بكسلات.
  static Uint8List? _decodeFromStoredPixels(Uint8List bytes) {
    var offset = _pngSignature.length;
    int? width;
    int? height;
    final idat = BytesBuilder(copy: false);
    var sawIend = false;

    while (offset + 12 <= bytes.length) {
      final length = ByteData.sublistView(
        bytes,
        offset,
        offset + 4,
      ).getUint32(0, Endian.big);
      final dataStart = offset + 8;
      final dataEnd = dataStart + length;
      if (length > bytes.length || dataEnd + 4 > bytes.length) return null;

      final storedCrc = ByteData.sublistView(
        bytes,
        dataEnd,
        dataEnd + 4,
      ).getUint32(0, Endian.big);
      if (_crc32(bytes, offset + 4, dataEnd) != storedCrc) return null;

      final type = String.fromCharCodes(bytes, offset + 4, offset + 8);
      if (type == 'IHDR') {
        if (length != 13) return null;
        final header = ByteData.sublistView(bytes, dataStart, dataEnd);
        width = header.getUint32(0, Endian.big);
        height = header.getUint32(4, Endian.big);
        // RGB بعمق 8، من غير interlace. غير كده مش شكلنا.
        if (header.getUint8(8) != 8 ||
            header.getUint8(9) != 2 ||
            header.getUint8(10) != 0 ||
            header.getUint8(11) != 0 ||
            header.getUint8(12) != 0) {
          return null;
        }
      } else if (type == 'IDAT') {
        idat.add(Uint8List.sublistView(bytes, dataStart, dataEnd));
      } else if (type == 'IEND') {
        sawIend = true;
        break;
      }

      offset = dataEnd + 4;
    }

    if (!sawIend || width == null || height == null) return null;
    if (width <= 0 || height <= 0) return null;

    final scanlines = _inflateStored(idat.takeBytes());
    if (scanlines == null) return null;

    const channels = 3;
    final rowLength = 1 + width * channels;
    if (scanlines.length != height * rowLength) return null;

    final payload = Uint8List(width * height * channels);
    for (var y = 0; y < height; y++) {
      final rowStart = y * rowLength;
      if (scanlines[rowStart] != 0) return null;
      payload.setRange(
        y * width * channels,
        (y + 1) * width * channels,
        scanlines,
        rowStart + 1,
      );
    }

    return _packageFromPayload(payload, 0, payload.length);
  }

  /// فك zlib stored blocks اللي [encode] بيكتبها.
  static Uint8List? _inflateStored(Uint8List zlib) {
    // هيدر zlib (2 بايت) + Adler-32 في الآخر (4 بايت).
    if (zlib.length < 2 + 5 + 4) return null;
    if ((zlib[0] & 0x0F) != 8) return null;
    if (((zlib[0] << 8) + zlib[1]) % 31 != 0) return null;
    if ((zlib[1] & 0x20) != 0) return null; // مفيش preset dictionary.

    final dataEnd = zlib.length - 4;
    var offset = 2;
    final out = BytesBuilder(copy: false);

    while (true) {
      if (offset + 5 > dataEnd) return null;
      final blockHeader = zlib[offset++];
      if (blockHeader != 0 && blockHeader != 1) return null;

      final length = zlib[offset] | (zlib[offset + 1] << 8);
      final complement = zlib[offset + 2] | (zlib[offset + 3] << 8);
      offset += 4;
      if (complement != (length ^ 0xFFFF)) return null;
      if (offset + length > dataEnd) return null;

      out.add(Uint8List.sublistView(zlib, offset, offset + length));
      offset += length;

      if (blockHeader == 1) break;
    }

    if (offset != dataEnd) return null;

    final result = out.takeBytes();
    final storedAdler = ByteData.sublistView(
      zlib,
      dataEnd,
    ).getUint32(0, Endian.big);
    if (_adler32(result) != storedAdler) return null;

    return result;
  }

  /// قراءة الحزمة من بكسلات صورة PNG اتحفظت بأداة تانية.
  static Uint8List? _decodeFromPixels(Uint8List pngBytes) {
    final image_lib.Image? picture;
    try {
      picture = image_lib.decodePng(pngBytes);
    } catch (_) {
      return null;
    }
    if (picture == null) return null;

    const channels = 3;
    final bytes = Uint8List(picture.width * picture.height * channels);
    var offset = 0;
    for (var y = 0; y < picture.height; y++) {
      for (var x = 0; x < picture.width; x++) {
        final pixel = picture.getPixel(x, y);
        bytes[offset] = pixel.r.toInt() & 0xFF;
        bytes[offset + 1] = pixel.g.toInt() & 0xFF;
        bytes[offset + 2] = pixel.b.toInt() & 0xFF;
        offset += channels;
      }
    }

    return _packageFromPayload(bytes, 0, bytes.length);
  }

  /// بيركّب chunk PNG: الطول + النوع + البيانات + الـ CRC.
  static Uint8List _chunk(String type, List<int> data) {
    final chunk = Uint8List(12 + data.length);
    final view = ByteData.sublistView(chunk)
      ..setUint32(0, data.length, Endian.big);
    chunk.setRange(4, 8, type.codeUnits);
    chunk.setRange(8, 8 + data.length, data);
    view.setUint32(
      8 + data.length,
      _crc32(chunk, 4, 8 + data.length),
      Endian.big,
    );
    return chunk;
  }

  /// تدفّق zlib فيه blocks غير مضغوطة (stored).
  ///
  /// مكتوب بالإيد عشان يشتغل على الويب من غير dart:io،
  /// وعشان قراءته تبقى تحليل بايتات بس. كل block آخره
  /// 65535 بايت، وهو حد طول الـ stored block في DEFLATE.
  static Uint8List _storedZlib(Uint8List raw) {
    final builder = BytesBuilder(copy: false)
      ..add(const <int>[0x78, 0x01]); // رأس zlib

    var offset = 0;
    while (true) {
      final remaining = raw.length - offset;
      final length = math.min(remaining, 65535);
      final isLast = offset + length == raw.length;
      final complement = length ^ 0xFFFF;

      builder.add(<int>[
        isLast ? 1 : 0, // آخر block + غير مضغوط
        length & 0xFF,
        (length >> 8) & 0xFF,
        complement & 0xFF,
        (complement >> 8) & 0xFF,
      ]);
      builder.add(Uint8List.sublistView(raw, offset, offset + length));
      offset += length;

      if (isLast) break;
    }

    final adler = _adler32(raw);
    builder.add(<int>[
      (adler >> 24) & 0xFF,
      (adler >> 16) & 0xFF,
      (adler >> 8) & 0xFF,
      adler & 0xFF,
    ]);

    return builder.takeBytes();
  }

  /// CRC-32 زي اللي PNG بيستخدمه.
  static int _crc32(Uint8List bytes, int start, int end) {
    var crc = 0xFFFFFFFF;
    for (var index = start; index < end; index++) {
      crc = _crcTable[(crc ^ bytes[index]) & 0xFF] ^ (crc >> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  /// Adler-32 اللي zlib بيحطه في آخر التدفّق.
  static int _adler32(List<int> bytes) {
    var a = 1;
    var b = 0;
    for (final byte in bytes) {
      a = (a + byte) % 65521;
      b = (b + a) % 65521;
    }
    return ((b << 16) | a) & 0xFFFFFFFF;
  }

  static final List<int> _crcTable = List<int>.generate(256, (index) {
    var value = index;
    for (var bit = 0; bit < 8; bit++) {
      value = (value & 1) == 1 ? 0xEDB88320 ^ (value >> 1) : value >> 1;
    }
    return value;
  });
}

/// نتيجة [EncryptedPng.decode] المخزّنة، عشان نميّز بين
/// "لسه محسبناهاش" و"حسبناها وطلعت `null`".
class _DecodedPackage {
  const _DecodedPackage(this.package);

  final Uint8List? package;
}
