import 'dart:convert';
import 'dart:typed_data';

/// Conversao de bytes de imagem para Base64 (puro ou Data URI).
abstract final class ImageBase64Converter {
  static String paraBase64(Uint8List bytes) => base64Encode(bytes);

  static String paraDataUri(Uint8List bytes) =>
      'data:${detectarMimeType(bytes)};base64,${paraBase64(bytes)}';

  /// Tipo MIME pelos numeros magicos do arquivo (independe da extensao).
  static String detectarMimeType(Uint8List bytes) {
    bool startsWith(List<int> magic) {
      if (bytes.length < magic.length) return false;
      for (var i = 0; i < magic.length; i++) {
        if (bytes[i] != magic[i]) return false;
      }
      return true;
    }

    if (startsWith([0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (startsWith([0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    if (startsWith(const [0x47, 0x49, 0x46, 0x38])) return 'image/gif';
    if (bytes.length >= 12 &&
        startsWith(const [0x52, 0x49, 0x46, 0x46]) &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return 'application/octet-stream';
  }
}
