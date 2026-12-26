import '../../domain/entities/agendamento.dart';
import '../../domain/entities/comprovante.dart';

/// Periodo dos graficos do painel.
enum PeriodoGrafico { semanal, mensal, anual }

/// Um ponto de grafico (rotulo do eixo x + valor).
class PeriodoPonto {
  const PeriodoPonto(this.rotulo, this.valor);
  final String rotulo;
  final double valor;
}

/// Calculos dos indicadores/graficos do painel a partir dos
/// agendamentos e comprovantes ja carregados. Funcoes puras (sem
/// tela/banco), testaveis com datas fixas.
///
/// Granularidade por periodo:
/// - semanal: ultimos 7 dias (1 barra por dia);
/// - mensal:  semanas do mes atual (1 barra por semana);
/// - anual:   meses do ano atual ate o mes corrente (1 barra/mes).
/// Agendamentos cancelados nao entram nas contagens.
abstract final class EstatisticasService {
  static const mesesAbrev = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];
  static const diasSemanaAbrev = [
    'seg',
    'ter',
    'qua',
    'qui',
    'sex',
    'sab',
    'dom',
  ];

  /// Baldes (inicio/fim) do periodo, em ordem cronologica.
  static List<({String rotulo, DateTime inicio, DateTime fim})> baldes(
    PeriodoGrafico periodo,
    DateTime hoje,
  ) {
    final hojeLimpo = DateTime(hoje.year, hoje.month, hoje.day);
    return switch (periodo) {
      PeriodoGrafico.semanal => [
        for (var i = 6; i >= 0; i--)
          (
            rotulo:
                diasSemanaAbrev[hojeLimpo.subtract(Duration(days: i)).weekday -
                    1],
            inicio: hojeLimpo.subtract(Duration(days: i)),
            fim: hojeLimpo.subtract(Duration(days: i - 1)),
          ),
      ],
      PeriodoGrafico.mensal => [
        for (
          var inicio = DateTime(hoje.year, hoje.month, 1);
          inicio.month == hoje.month && inicio.year == hoje.year;
          inicio = inicio.add(const Duration(days: 7))
        )
          (
            rotulo: 'Sem ${inicio.day ~/ 7 + 1}',
            inicio: inicio,
            fim: inicio.add(const Duration(days: 7)),
          ),
      ],
      PeriodoGrafico.anual => [
        for (var m = 1; m <= hoje.month; m++)
          (
            rotulo: mesesAbrev[m - 1],
            inicio: DateTime(hoje.year, m, 1),
            fim: DateTime(hoje.year, m + 1, 1),
          ),
      ],
    };
  }

  static bool _noBalde(
    DateTime data,
    ({String rotulo, DateTime inicio, DateTime fim}) balde,
  ) => !data.isBefore(balde.inicio) && data.isBefore(balde.fim);

  static bool _conta(Agendamento a) => a.status != AgendamentoStatus.cancelado;

  /// Soma das vendas (comprovantes) por balde do periodo.
  static List<PeriodoPonto> vendasPorPeriodo(
    List<Comprovante> comprovantes,
    PeriodoGrafico periodo,
    DateTime hoje,
  ) => [
    for (final balde in baldes(periodo, hoje))
      PeriodoPonto(
        balde.rotulo,
        comprovantes
            .where((c) => _noBalde(c.dataPagamento, balde))
            .fold(0.0, (soma, c) => soma + c.valor),
      ),
  ];

  /// Quantidade de visitas de um servico (ex.: Consulta) por balde.
  static List<PeriodoPonto> visitasPorPeriodo(
    List<Agendamento> agendamentos,
    String servico,
    PeriodoGrafico periodo,
    DateTime hoje,
  ) => [
    for (final balde in baldes(periodo, hoje))
      PeriodoPonto(
        balde.rotulo,
        agendamentos
            .where(
              (a) =>
                  _conta(a) &&
                  a.servico == servico &&
                  _noBalde(a.dataHora, balde),
            )
            .length
            .toDouble(),
      ),
  ];

  /// Total de visitas de um servico no periodo inteiro
  /// (banho e tosa, retornos etc.).
  static int totalServico(
    List<Agendamento> agendamentos,
    String servico,
    PeriodoGrafico periodo,
    DateTime hoje,
  ) => visitasPorPeriodo(
    agendamentos,
    servico,
    periodo,
    hoje,
  ).fold(0, (soma, p) => soma + p.valor.toInt());

  /// Distribuicao para o grafico de pizza/donut no periodo:
  /// Consulta, Banho e Tosa, Retorno e Outros.
  static Map<String, int> distribuicaoServicos(
    List<Agendamento> agendamentos,
    PeriodoGrafico periodo,
    DateTime hoje,
  ) {
    final buckets = baldes(periodo, hoje);
    final resultado = <String, int>{
      'Consulta': 0,
      'Banho e Tosa': 0,
      'Retorno': 0,
      'Outros': 0,
    };
    for (final agendamento in agendamentos) {
      if (!_conta(agendamento)) continue;
      if (!buckets.any((b) => _noBalde(agendamento.dataHora, b))) continue;
      final chave = resultado.containsKey(agendamento.servico)
          ? agendamento.servico
          : 'Outros';
      resultado[chave] = resultado[chave]! + 1;
    }
    return resultado;
  }
}
