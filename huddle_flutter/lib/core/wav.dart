import 'dart:typed_data';

const recordingRate = 16000;

/// Wraps 16-bit mono PCM in a WAV header, so a recording never touches storage.
ByteData wavFromPcm(Uint8List pcm) {
  final data = ByteData(44 + pcm.length);
  void ascii(int at, String text) {
    for (var i = 0; i < text.length; i++) {
      data.setUint8(at + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + pcm.length, Endian.little);
  ascii(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, recordingRate, Endian.little)
    ..setUint32(28, recordingRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, pcm.length, Endian.little);
  data.buffer.asUint8List().setAll(44, pcm);
  return data;
}
