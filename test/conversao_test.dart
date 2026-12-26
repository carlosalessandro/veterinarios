import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/data/services/device_image_service.dart';
import 'package:veterinario/data/services/image_base64_converter.dart';
import 'package:veterinario/presentation/viewmodels/conversao_viewmodel.dart';

class _FakeImageService extends DeviceImageService {
  @override
  Future<ImagemSelecionada?> capturarCamera({
    double? maxWidth,
    int imageQuality = 100,
  }) async => (
    bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]),
    nome: 'foto.jpg',
    mimeType: 'image/jpeg',
  );

  @override
  Future<ImagemSelecionada?> escolherDaGaleria({
    double? maxWidth,
    int imageQuality = 100,
  }) async => (
    bytes: Uint8List.fromList([1, 2, 3]),
    nome: 'galeria.bin',
    mimeType: 'application/octet-stream',
  );
}

void main() {
  group('ImageBase64Converter', () {
    test('converte bytes para Base64 puro', () {
      expect(
        ImageBase64Converter.paraBase64(Uint8List.fromList([1, 2, 3])),
        'AQID',
      );
    });

    test('detecta o tipo MIME pelos numeros magicos', () {
      expect(
        ImageBase64Converter.detectarMimeType(
          Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        ),
        'image/jpeg',
      );
      expect(
        ImageBase64Converter.detectarMimeType(
          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
        ),
        'image/png',
      );
      expect(
        ImageBase64Converter.detectarMimeType(Uint8List.fromList([1, 2])),
        'application/octet-stream',
      );
    });

    test('Data URI inclui o prefixo data:<mime>;base64,', () {
      final uri = ImageBase64Converter.paraDataUri(
        Uint8List.fromList([0xFF, 0xD8, 0xFF]),
      );
      expect(uri, startsWith('data:image/jpeg;base64,/9j/'));
    });
  });

  group('ConversaoViewModel', () {
    test('camera: converte a imagem e expoe o texto', () async {
      final vm = ConversaoViewModel(_FakeImageService());
      expect(vm.temImagem, isFalse);

      await vm.capturarFoto();

      expect(vm.temImagem, isTrue);
      expect(vm.nomeArquivo, 'foto.jpg');
      expect(vm.mimeType, 'image/jpeg');
      expect(
        vm.textoConvertido,
        ImageBase64Converter.paraBase64(vm.imagemBytes!),
      );
      expect(vm.tamanhoBase64, vm.textoConvertido.length);
    });

    test('galeria + formato Data URI + limpar', () async {
      final vm = ConversaoViewModel(_FakeImageService());
      await vm.escolherDaGaleria();
      expect(vm.nomeArquivo, 'galeria.bin');

      vm.definirFormato(FormatoConversao.dataUri);
      expect(
        vm.textoConvertido,
        startsWith('data:application/octet-stream;base64,'),
      );

      vm.limpar();
      expect(vm.temImagem, isFalse);
      expect(vm.textoConvertido, '');
    });
  });
}
