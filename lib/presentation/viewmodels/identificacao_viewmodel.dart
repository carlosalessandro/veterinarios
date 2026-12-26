import 'package:flutter/foundation.dart';

import '../../data/services/device_image_service.dart';
import '../../data/services/ollama_vision_service.dart';
import '../../domain/entities/identificacao_animal.dart';

/// ViewModel da tela Identificacao: captura a foto (camera/galeria),
/// envia ao Ollama local e expoe o resultado (especie, raca, peso...).
class IdentificacaoViewModel extends ChangeNotifier {
  IdentificacaoViewModel(
    this._ollamaService, [
    DeviceImageService? imageService,
  ]) : _imageService = imageService ?? DeviceImageService();

  final OllamaVisionService _ollamaService;
  final DeviceImageService _imageService;

  Uint8List? _imagemBytes;
  IdentificacaoAnimal? _resultado;
  bool _isAnalyzing = false;
  String? _errorMessage;

  Uint8List? get imagemBytes => _imagemBytes;
  IdentificacaoAnimal? get resultado => _resultado;
  bool get isAnalyzing => _isAnalyzing;
  String? get errorMessage => _errorMessage;
  bool get temImagem => _imagemBytes != null;

  String get ollamaBaseUrl => _ollamaService.baseUrl;
  String get ollamaModel => _ollamaService.model;

  /// Ajusta endereco/modelo do Ollama (campos da tela de configuracao).
  void configurar({required String baseUrl, required String model}) {
    _ollamaService.baseUrl = baseUrl.trim().replaceAll(RegExp(r'/$'), '');
    _ollamaService.model = model.trim();
  }

  Future<void> capturarFoto() => _escolherImagem(camera: true);
  Future<void> escolherDaGaleria() => _escolherImagem(camera: false);

  Future<void> _escolherImagem({required bool camera}) async {
    try {
      // Foto menor (1280px/80%) para a IA responder mais rapido.
      final imagem = camera
          ? await _imageService.capturarCamera(maxWidth: 1280, imageQuality: 80)
          : await _imageService.escolherDaGaleria(
              maxWidth: 1280,
              imageQuality: 80,
            );
      if (imagem == null) return; // usuario cancelou
      _imagemBytes = imagem.bytes;
      _resultado = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage =
          'Nao foi possivel abrir a ${camera ? 'camera' : 'galeria'}. '
          'Verifique as permissoes do aparelho.';
      debugPrint('IdentificacaoViewModel.pickImage: $e');
      notifyListeners();
    }
  }

  Future<void> analisar() async {
    final bytes = _imagemBytes;
    if (bytes == null || _isAnalyzing) return;
    _isAnalyzing = true;
    _errorMessage = null;
    _resultado = null;
    notifyListeners();
    try {
      _resultado = await _ollamaService.analisarImagem(bytes);
    } on OllamaException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Erro inesperado ao analisar a imagem.';
      debugPrint('IdentificacaoViewModel.analisar: $e');
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }
}
