import 'package:flutter/foundation.dart';

import '../../data/services/device_image_service.dart';
import '../../data/services/image_base64_converter.dart';

/// Formato da saida convertida.
enum FormatoConversao { base64Puro, dataUri }

/// ViewModel da tela Conversao: imagem da camera/galeria -> Base64.
class ConversaoViewModel extends ChangeNotifier {
  ConversaoViewModel([DeviceImageService? imageService])
    : _imageService = imageService ?? DeviceImageService();

  final DeviceImageService _imageService;

  Uint8List? _imagemBytes;
  String _nomeArquivo = '';
  FormatoConversao _formato = FormatoConversao.base64Puro;
  String? _errorMessage;

  Uint8List? get imagemBytes => _imagemBytes;
  String get nomeArquivo => _nomeArquivo;
  FormatoConversao get formato => _formato;
  String? get errorMessage => _errorMessage;
  bool get temImagem => _imagemBytes != null;

  /// Tipo real da imagem (pelos numeros magicos dos bytes).
  String get mimeType => _imagemBytes == null
      ? ''
      : ImageBase64Converter.detectarMimeType(_imagemBytes!);

  /// Texto convertido completo (copiar usa isto, nao a previa truncada).
  String get textoConvertido {
    final bytes = _imagemBytes;
    if (bytes == null) return '';
    return _formato == FormatoConversao.dataUri
        ? ImageBase64Converter.paraDataUri(bytes)
        : ImageBase64Converter.paraBase64(bytes);
  }

  int get tamanhoBase64 => textoConvertido.length;

  /// Previa limitada para a tela nao travar com textos de varios MB.
  String get previaTexto {
    final texto = textoConvertido;
    const limite = 4000;
    return texto.length <= limite ? texto : '${texto.substring(0, limite)}...';
  }

  bool get previaTruncada => textoConvertido.length > 4000;

  String get tamanhoOriginalFormatado {
    final bytes = _imagemBytes?.length ?? 0;
    if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  void definirFormato(FormatoConversao formato) {
    _formato = formato;
    notifyListeners();
  }

  void limpar() {
    _imagemBytes = null;
    _nomeArquivo = '';
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> capturarFoto() => _escolherImagem(camera: true);
  Future<void> escolherDaGaleria() => _escolherImagem(camera: false);

  Future<void> _escolherImagem({required bool camera}) async {
    try {
      // Sem compressao/redimensionamento: converte a imagem original.
      final imagem = camera
          ? await _imageService.capturarCamera()
          : await _imageService.escolherDaGaleria();
      if (imagem == null) return; // usuario cancelou
      _imagemBytes = imagem.bytes;
      _nomeArquivo = imagem.nome;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage =
          'Nao foi possivel abrir a ${camera ? 'camera' : 'galeria'}. '
          'Verifique as permissoes do aparelho.';
      debugPrint('ConversaoViewModel.pickImage: $e');
      notifyListeners();
    }
  }
}
