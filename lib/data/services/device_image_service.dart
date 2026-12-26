import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Imagem escolhida pelo usuario (bytes + metadados basicos).
typedef ImagemSelecionada = ({Uint8List bytes, String nome, String mimeType});

/// Captura de imagem do dispositivo (camera ou galeria), usada pelas
/// telas Identificacao e Conversao. Retorna null quando o usuario
/// cancela a selecao.
class DeviceImageService {
  DeviceImageService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<ImagemSelecionada?> capturarCamera({
    double? maxWidth,
    int imageQuality = 100,
  }) =>
      _pick(ImageSource.camera, maxWidth: maxWidth, imageQuality: imageQuality);

  Future<ImagemSelecionada?> escolherDaGaleria({
    double? maxWidth,
    int imageQuality = 100,
  }) => _pick(
    ImageSource.gallery,
    maxWidth: maxWidth,
    imageQuality: imageQuality,
  );

  Future<ImagemSelecionada?> _pick(
    ImageSource source, {
    double? maxWidth,
    required int imageQuality,
  }) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: maxWidth,
      imageQuality: imageQuality,
    );
    if (file == null) return null;
    return (
      bytes: await file.readAsBytes(),
      nome: file.name,
      mimeType: file.mimeType ?? 'application/octet-stream',
    );
  }
}
