import 'dart:typed_data';

/// Creates a 1x1 solid-color BMP image in memory for offline demo previews.
Uint8List solidBmp(int r, int g, int b) {
  final bytes = Uint8List(58);
  final bd = ByteData.sublistView(bytes);
  bytes[0] = 0x42;
  bytes[1] = 0x4D;
  bd
    ..setUint32(2, 58, Endian.little)
    ..setUint32(10, 54, Endian.little)
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, 1, Endian.little)
    ..setInt32(22, 1, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, 24, Endian.little);
  bytes[54] = b;
  bytes[55] = g;
  bytes[56] = r;
  bytes[57] = 0;
  return bytes;
}
