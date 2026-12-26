import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:veterinario/data/services/ollama_vision_service.dart';
import 'package:veterinario/domain/entities/identificacao_animal.dart';
import 'package:veterinario/presentation/viewmodels/identificacao_viewmodel.dart';

void main() {
  group('OllamaVisionService (contrato HTTP, sem servidor real)', () {
    test('envia imagem base64 e interpreta o JSON da IA', () async {
      late http.Request captured;
      final mock = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'response':
                '```json\n{"especie":"Cachorro","raca":"Labrador",'
                '"peso_min_kg":25,"peso_max_kg":34,"porte":"Grande",'
                '"cor_predominante":"Preto","caracteristicas":"Orelhas caidas",'
                '"confianca":0.82}\n```',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = OllamaVisionService(
        baseUrl: 'http://10.0.2.2:11434',
        model: 'llama3.2-vision',
        client: mock,
      );
      final result = await service.analisarImagem(
        Uint8List.fromList([1, 2, 3]),
      );

      expect(result.raca, 'Labrador');
      expect(result.especie, 'Cachorro');
      expect(result.pesoMedioKg, 29.5);
      expect(result.faixaPeso, '25,0 a 34,0 kg');
      expect(result.confianca, 0.82);

      final body =
          jsonDecode(
                captured.url.path == '/api/generate' ? captured.body : '{}',
              )
              as Map<String, dynamic>;
      expect(captured.url.toString(), 'http://10.0.2.2:11434/api/generate');
      expect(body['model'], 'llama3.2-vision');
      expect(body['stream'], isFalse);
      expect((body['images'] as List).single, base64Encode([1, 2, 3]));
    });

    test('erro de conexao vira mensagem amigavel', () async {
      final mock = MockClient((_) async {
        throw http.ClientException('connection failed');
      });
      final service = OllamaVisionService(client: mock);
      expect(
        () => service.analisarImagem(Uint8List.fromList([1])),
        throwsA(
          isA<OllamaException>().having(
            (e) => e.message,
            'message',
            contains('Nao foi possivel conectar ao Ollama'),
          ),
        ),
      );
    });

    test('status != 200 cita o erro e o modelo', () async {
      final mock = MockClient(
        (_) async => http.Response('model not found', 404),
      );
      final service = OllamaVisionService(client: mock);
      expect(
        () => service.analisarImagem(Uint8List.fromList([1])),
        throwsA(
          isA<OllamaException>().having((e) => e.message, 'm', contains('404')),
        ),
      );
    });
  });

  group('IdentificacaoAnimal.fromJson', () {
    test('aceita variacoes de nome de campo e confianca em %', () {
      final animal = IdentificacaoAnimal.fromJson({
        'species': 'Gato',
        'breed': 'Siames',
        'peso_kg': '4,5',
        'confidence': 90,
      });
      expect(animal.raca, 'Siames');
      expect(animal.pesoMedioKg, 4.5);
      expect(animal.confianca, 0.9);
      expect(animal.faixaPeso, '4,5 kg');
    });
  });

  test('IdentificacaoViewModel expoe o resultado da analise', () async {
    final vm = IdentificacaoViewModel(_FakeOllamaService());
    // Simula imagem ja capturada injetando bytes via analisar nao e
    // possivel sem picker; validamos configuracao + estado inicial.
    expect(vm.temImagem, isFalse);
    vm.configurar(baseUrl: 'http://10.0.2.2:11434/', model: 'llava');
    expect(vm.ollamaBaseUrl, 'http://10.0.2.2:11434');
    expect(vm.ollamaModel, 'llava');
    await vm.analisar(); // sem imagem: nao chama a IA
    expect(vm.resultado, isNull);
    expect(vm.isAnalyzing, isFalse);
  });
}

class _FakeOllamaService extends OllamaVisionService {
  @override
  Future<IdentificacaoAnimal> analisarImagem(Uint8List imagemBytes) async {
    return const IdentificacaoAnimal(especie: 'Cachorro', raca: 'Poodle');
  }
}
