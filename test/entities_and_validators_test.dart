import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/core/utils/formatters.dart';
import 'package:veterinario/core/utils/validators.dart';
import 'package:veterinario/domain/entities/agendamento.dart';
import 'package:veterinario/domain/entities/cliente.dart';
import 'package:veterinario/domain/entities/comprovante.dart';
import 'package:veterinario/domain/entities/funcionario.dart';

void main() {
  group('Entidades toMap/fromMap', () {
    test('Cliente roundtrip sem id (novo)', () {
      const cliente = Cliente(
        nome: 'Ana',
        telefone: '1199',
        email: 'ana@e.com',
      );
      final restored = Cliente.fromMap(cliente.toMap());
      expect(restored.nome, 'Ana');
      expect(restored.id, isNull);
    });

    test('Funcionario ativo vira 1 no mapa e volta como true', () {
      const f = Funcionario(
        id: 7,
        nome: 'Maria',
        cargo: 'Veterinario',
        telefone: '1188',
        email: 'maria@vet.com',
        senha: '123456',
      );
      expect(f.toMap()['ativo'], 1);
      expect(Funcionario.fromMap(f.toMap()).ativo, isTrue);
      expect(Funcionario.fromMap({...f.toMap(), 'ativo': 0}).ativo, isFalse);

      // Banco antigo sem coluna usuario: login cai para o prefixo do e-mail.
      final legado = {...f.toMap(), 'email': 'maria@veterinario.com'}
        ..remove('usuario');
      expect(Funcionario.fromMap(legado).usuario, 'maria');
    });

    test('Agendamento guarda ISO8601 e status por nome', () {
      final a = Agendamento(
        clienteId: 1,
        funcionarioId: 2,
        pet: 'Rex',
        servico: 'Vacina',
        dataHora: DateTime(2026, 12, 25, 14, 30),
        status: AgendamentoStatus.confirmado,
      );
      final map = a.toMap();
      expect(map['data_hora'], '2026-12-25T14:30:00.000');
      expect(map['status'], 'confirmado');
      final restored = Agendamento.fromMap(map);
      expect(restored.dataHora, a.dataHora);
      expect(restored.status, AgendamentoStatus.confirmado);
    });

    test('Comprovante roundtrip (valor e forma de pagamento)', () {
      final c = Comprovante(
        clienteId: 3,
        funcionarioId: 2,
        pet: 'Rex',
        servico: 'Vacina',
        valor: 150.75,
        formaPagamento: FormaPagamento.cartaoCredito,
        dataPagamento: DateTime(2026, 12, 25, 14, 30),
      );
      final restored = Comprovante.fromMap(c.toMap());
      expect(restored.valor, 150.75);
      expect(restored.formaPagamento, FormaPagamento.cartaoCredito);
      expect(restored.dataPagamento, c.dataPagamento);
      expect(restored.agendamentoId, isNull);
    });

    test('Formatters.money formata em reais', () {
      expect(Formatters.money(1234.5), 'R\$ 1.234,50');
      expect(Formatters.money(0.5), 'R\$ 0,50');
      expect(Formatters.money(150), 'R\$ 150,00');
    });
  });

  group('Validators', () {
    test('e-mail invalido e valido', () {
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('ana@vet.com'), isNull);
    });

    test('senha curta', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('telefone', () {
      expect(Validators.phone('(11) 98888-0001'), isNull);
      expect(Validators.phone('123'), isNotNull);
    });
  });
}
