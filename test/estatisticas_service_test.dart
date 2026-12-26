import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/data/services/estatisticas_service.dart';
import 'package:veterinario/domain/entities/agendamento.dart';
import 'package:veterinario/domain/entities/comprovante.dart';
import 'package:veterinario/presentation/viewmodels/dashboard_viewmodel.dart';

import 'fakes.dart';

Agendamento _visita(
  String servico,
  DateTime data, {
  AgendamentoStatus? status,
}) => Agendamento(
  clienteId: 1,
  funcionarioId: 1,
  pet: 'Rex',
  servico: servico,
  dataHora: data,
  status: status ?? AgendamentoStatus.concluido,
);

Comprovante _recibo(double valor, DateTime data) => Comprovante(
  clienteId: 1,
  servico: 'Consulta',
  valor: valor,
  formaPagamento: FormaPagamento.pix,
  dataPagamento: data,
);

void main() {
  final hoje = DateTime(2026, 12, 25, 14, 30);

  group('EstatisticasService', () {
    test('vendas semanal: ultimos 7 dias, soma por dia', () {
      final pontos = EstatisticasService.vendasPorPeriodo(
        [
          _recibo(100, DateTime(2026, 12, 25, 10)),
          _recibo(50, DateTime(2026, 12, 22, 10)),
          _recibo(999, DateTime(2026, 11, 1)), // fora da semana
        ],
        PeriodoGrafico.semanal,
        hoje,
      );

      expect(pontos.length, 7);
      expect(pontos.last.valor, 100);
      expect(pontos.fold<double>(0, (s, p) => s + p.valor), 150);
    });

    test('consultas mensal: semanas do mes, cancelada nao conta', () {
      final visitas = [
        _visita('Consulta', DateTime(2026, 12, 2)),
        _visita('Consulta', DateTime(2026, 12, 20)),
        _visita(
          'Consulta',
          DateTime(2026, 12, 10),
          status: AgendamentoStatus.cancelado,
        ),
        _visita('Retorno', DateTime(2026, 12, 20)),
        _visita('Banho e Tosa', DateTime(2026, 12, 5)),
        _visita('Consulta', DateTime(2026, 11, 20)), // outro mes
      ];

      final pontos = EstatisticasService.visitasPorPeriodo(
        visitas,
        'Consulta',
        PeriodoGrafico.mensal,
        hoje,
      );
      expect(pontos.fold<double>(0, (s, p) => s + p.valor), 2);
      expect(
        EstatisticasService.totalServico(
          visitas,
          'Banho e Tosa',
          PeriodoGrafico.mensal,
          hoje,
        ),
        1,
      );
      expect(
        EstatisticasService.totalServico(
          visitas,
          'Retorno',
          PeriodoGrafico.mensal,
          hoje,
        ),
        1,
      );
    });

    test('anual: meses do ano ate o mes corrente', () {
      final pontos = EstatisticasService.vendasPorPeriodo(
        [
          _recibo(200, DateTime(2026, 1, 15)),
          _recibo(300, DateTime(2025, 12, 15)), // ano anterior, fora
        ],
        PeriodoGrafico.anual,
        hoje,
      );

      expect(pontos.length, 12); // dezembro e o mes corrente
      expect(pontos.first.rotulo, 'jan');
      expect(pontos.first.valor, 200);
      expect(pontos.fold<double>(0, (s, p) => s + p.valor), 200);
    });

    test('distribuicao: Consulta/Banho/Retorno/Outros no periodo', () {
      final distribuicao = EstatisticasService.distribuicaoServicos(
        [
          _visita('Consulta', DateTime(2026, 12, 2)),
          _visita('Consulta', DateTime(2026, 12, 3)),
          _visita('Banho e Tosa', DateTime(2026, 12, 3)),
          _visita('Retorno', DateTime(2026, 12, 3)),
          _visita('Vacina', DateTime(2026, 12, 3)), // cai em Outros
          _visita('Consulta', DateTime(2026, 6, 3)), // fora do mes
        ],
        PeriodoGrafico.mensal,
        hoje,
      );

      expect(distribuicao, {
        'Consulta': 2,
        'Banho e Tosa': 1,
        'Retorno': 1,
        'Outros': 1,
      });
    });
  });

  test('DashboardViewModel troca o periodo e recalcula as series', () async {
    final agendamentos = FakeAgendamentoRepository();
    final comprovantes = FakeComprovanteRepository();
    final agora = DateTime.now();
    agendamentos.items.add(_visita('Consulta', agora));
    agendamentos.items.add(_visita('Banho e Tosa', agora));
    comprovantes.items.add(_recibo(120, agora));

    final vm = DashboardViewModel(
      FakeClienteRepository(),
      FakeFuncionarioRepository(),
      agendamentos,
      comprovantes,
    );
    await vm.load();

    expect(vm.periodo, PeriodoGrafico.mensal);
    expect(vm.totalVendasPeriodo, 120);
    expect(vm.totalConsultasPeriodo, 1);
    expect(vm.banhoETosaNoPeriodo, 1);
    expect(vm.distribuicaoServicos['Consulta'], 1);

    vm.definirPeriodo(PeriodoGrafico.semanal);
    expect(vm.vendasPorPeriodo.length, 7);
    expect(vm.totalConsultasPeriodo, 1);
  });
}
