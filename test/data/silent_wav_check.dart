import 'dart:typed_data';

/// Reads a RIFF/WAVE file and says whether iOS can play it as a silent
/// notification sound: Linear PCM, at least one sample, all zero, under 30 s.
class SilentWavCheck {
  SilentWavCheck(Uint8List bytes) : _data = ByteData.sublistView(bytes);

  static const maxSeconds = 30;

  final ByteData _data;

  bool get isWave => _tag(0) == 'RIFF' && _tag(8) == 'WAVE';

  bool get isPcm {
    final fmt = _chunk('fmt ');
    return fmt != null && _u16(fmt) == 1;
  }

  int get _bytesPerSecond => _u32(_chunk('fmt ')! + 8);

  int get _dataStart => _chunk('data') ?? 0;

  int get _dataLength => _dataStart == 0 ? 0 : _u32(_dataStart - 4);

  Duration get duration => Duration(
    microseconds:
        _dataLength * Duration.microsecondsPerSecond ~/ _bytesPerSecond,
  );

  bool get hasSamples => _dataLength > 0;

  bool get isAllZero {
    final start = _dataStart;
    for (var i = start; i < start + _dataLength; i++) {
      if (_data.getUint8(i) != 0) return false;
    }
    return true;
  }

  bool get isPlayableSilence =>
      isWave &&
      isPcm &&
      hasSamples &&
      isAllZero &&
      duration < const Duration(seconds: maxSeconds);

  /// The offset of [id]'s body, or null when the file has no such chunk.
  int? _chunk(String id) {
    var offset = 12;
    while (offset + 8 <= _data.lengthInBytes) {
      final length = _u32(offset + 4);
      if (_tag(offset) == id) return offset + 8;
      offset += 8 + length + (length.isOdd ? 1 : 0);
    }
    return null;
  }

  String _tag(int offset) =>
      String.fromCharCodes(Uint8List.sublistView(_data, offset, offset + 4));

  int _u16(int offset) => _data.getUint16(offset, Endian.little);

  int _u32(int offset) => _data.getUint32(offset, Endian.little);
}
