import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/domain/entities/comprovante.dart';
import 'package:veterinario/presentation/services/recibo_pdf_service.dart';

void main() {
  test('gera um PDF valido do recibo (cabecalho %PDF)', () async {
    final comprovante = Comprovante(
      id: 42,
      clienteId: 1,
      pet: 'Rex',
      servico: 'Vacina',
      valor: 150,
      formaPagamento: FormaPagamento.pix,
      dataPagamento: DateTime(2026, 12, 25, 14, 30),
    );

    final bytes = await ReciboPdfService().gerarPdf(
      comprovante: comprovante,
      clienteNome: 'Joao Pereira',
      funcionarioNome: 'Dra. Maria Silva',
      clienteCpf: '123.456.789-00',
    );

    expect(bytes.length, greaterThan(500));
    expect(String.fromCharCodes(Uint8List.sublistView(bytes, 0, 4)), '%PDF');
  });
}
