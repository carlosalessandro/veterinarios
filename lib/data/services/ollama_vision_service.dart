import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../domain/entities/identificacao_animal.dart';

/// Erro amigavel da integracao com o Ollama (mensagem pronta p/ tela).
class OllamaException implements Exception {
  OllamaException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Integracao OFFLINE com Ollama: envia a foto (base64) para um modelo
/// de visao (ex.: llama3.2-vision, llava) rodando localmente e pede,
/// em JSON, especie, raca e estimativa de peso (kg).
///
/// O servidor Ollama roda na maquina do usuario (`ollama serve`), na
/// mesma rede do celular — nenhum dado sai para a nuvem.
class OllamaVisionService {
  OllamaVisionService({
    this.baseUrl = 'http://localhost:11434',
    this.model = 'llama3.2-vision',
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// Ex.: http://localhost:11434 (PC), http://10.0.2.2:11434
  /// (emulador Android) ou http://192.168.0.10:11434 (celular + PC).
  String baseUrl;

  /// Modelo de visao instalado no Ollama (`ollama pull llama3.2-vision`).
  String model;

  final http.Client _client;

  static const String _prompt =
      'Voce e um veterinario experiente. Analise a foto deste animal e '
      'responda SOMENTE com um JSON (sem texto antes ou depois, sem '
      'markdown) com as chaves: especie, raca, peso_min_kg, peso_max_kg, '
      'peso_medio_kg, porte (pequeno/medio/grande), cor_predominante, '
      'caracteristicas e confianca (0 a 1). '
      'O peso deve ser uma estimativa em kg para um adulto saudavel '
      'desta raca e porte, considerando a condicao corporal visivel. '
      'Se nao der para identificar, use null nos campos incertos.';

  Future<IdentificacaoAnimal> analisarImagem(Uint8List imagemBytes) async {
    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/$'), '')}/api/generate',
    );
    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': model,
              'prompt': _prompt,
              'stream': false,
              'images': [base64Encode(imagemBytes)],
            }),
          )
          .timeout(const Duration(seconds: 180));
    } on TimeoutException {
      throw OllamaException(
        'O Ollama demorou demais para responder. Tente uma foto menor '
        'ou um modelo mais leve.',
      );
    } on http.ClientException {
      throw OllamaException(
        'Nao foi possivel conectar ao Ollama em $baseUrl. '
        'Verifique se o servidor esta rodando (ollama serve), se o '
        'aparelho esta na mesma rede e se o endereco esta correto '
        '(no emulador Android use http://10.0.2.2:11434).',
      );
    }

    if (response.statusCode != 200) {
      throw OllamaException(
        'Ollama respondeu erro ${response.statusCode}. '
        'Confira se o modelo "$model" esta instalado '
        '(ollama pull $model).',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final texto = decoded['response'] as String? ?? '';
    return IdentificacaoAnimal.fromJson(extrairJson(texto));
  }

  /// Modelos de visao as vezes embrulham o JSON em texto/markdown;
  /// extrai o primeiro objeto {...} da resposta.
  static Map<String, dynamic> extrairJson(String texto) {
    final start = texto.indexOf('{');
    final end = texto.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw OllamaException(
        'A IA nao retornou um resultado valido. Tente outra foto.',
      );
    }
    try {
      return jsonDecode(texto.substring(start, end + 1))
          as Map<String, dynamic>;
    } on FormatException {
      throw OllamaException(
        'A IA retornou um formato inesperado. Tente outra foto '
        'ou outro modelo de visao.',
      );
    }
  }
}
