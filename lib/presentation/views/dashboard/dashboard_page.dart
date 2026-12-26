import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/services/estatisticas_service.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../widgets/agendamento_status_chip.dart';
import '../widgets/empty_state.dart';

/// Painel inicial: indicadores, graficos dinamicos (vendas e consultas
/// em barras por semana/mes/ano; distribuicao de servicos em donut;
/// totais de banho e tosa e retornos) e proximas visitas.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardViewModel(
        dependencies.clienteRepository,
        dependencies.funcionarioRepository,
        dependencies.agendamentoRepository,
        dependencies.comprovanteRepository,
      )..load(),
      child: const _DashboardView(),
    );
  }
}

/// Cores fixas por servico (grafico de pizza/donut + legenda).
const _coresServicos = <String, Color>{
  'Consulta': Color(0xFF2196F3),
  'Banho e Tosa': Color(0xFFFF9800),
  'Retorno': Color(0xFF9C27B0),
  'Outros': Color(0xFF9E9E9E),
};

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();

    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final rotuloPeriodo = switch (vm.periodo) {
      PeriodoGrafico.semanal => 'ultimos 7 dias',
      PeriodoGrafico.mensal => 'este mes',
      PeriodoGrafico.anual => 'este ano',
    };

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (vm.errorMessage != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(vm.errorMessage!),
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                icon: Icons.people_alt_outlined,
                label: 'Clientes',
                value: '${vm.totalClientes}',
              ),
              _StatCard(
                icon: Icons.badge_outlined,
                label: 'Funcionarios',
                value: '${vm.totalFuncionarios}',
              ),
              _StatCard(
                icon: Icons.calendar_today_outlined,
                label: 'Visitas hoje',
                value: '${vm.agendamentosHoje}',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ---- Periodo dos graficos -----------------------------------
          SegmentedButton<PeriodoGrafico>(
            segments: const [
              ButtonSegment(
                value: PeriodoGrafico.semanal,
                icon: Icon(Icons.view_week_outlined),
                label: Text('Semana'),
              ),
              ButtonSegment(
                value: PeriodoGrafico.mensal,
                icon: Icon(Icons.calendar_month_outlined),
                label: Text('Mes'),
              ),
              ButtonSegment(
                value: PeriodoGrafico.anual,
                icon: Icon(Icons.calendar_view_month_outlined),
                label: Text('Ano'),
              ),
            ],
            selected: {vm.periodo},
            onSelectionChanged: (selecao) => vm.definirPeriodo(selecao.first),
          ),
          const SizedBox(height: 16),

          // ---- Vendas (barras) ----------------------------------------
          _GraficoBarrasCard(
            titulo: 'Vendas',
            subtitulo: rotuloPeriodo,
            total: Formatters.money(vm.totalVendasPeriodo),
            pontos: vm.vendasPorPeriodo,
            cor: const Color(0xFF2E7D5B),
            dinheiro: true,
          ),
          const SizedBox(height: 16),

          // ---- Consultas (barras) -------------------------------------
          _GraficoBarrasCard(
            titulo: 'Consultas',
            subtitulo: rotuloPeriodo,
            total: '${vm.totalConsultasPeriodo}',
            pontos: vm.consultasPorPeriodo,
            cor: const Color(0xFF2196F3),
            dinheiro: false,
          ),
          const SizedBox(height: 16),

          // ---- Banho e tosa / Retornos --------------------------------
          Row(
            children: [
              Expanded(
                child: _ServicoCard(
                  icon: Icons.content_cut_outlined,
                  cor: _coresServicos['Banho e Tosa']!,
                  titulo: 'Banho e Tosa',
                  valor: '${vm.banhoETosaNoPeriodo}',
                  subtitulo: rotuloPeriodo,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ServicoCard(
                  icon: Icons.refresh,
                  cor: _coresServicos['Retorno']!,
                  titulo: 'Retornos de consultas',
                  valor: '${vm.retornosNoPeriodo}',
                  subtitulo: rotuloPeriodo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ---- Distribuicao (donut) -----------------------------------
          _DonutServicosCard(distribuicao: vm.distribuicaoServicos),
          const SizedBox(height: 24),

          Text(
            'Proximas visitas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (vm.proximos.isEmpty)
            const EmptyState(
              icon: Icons.calendar_month_outlined,
              message: 'Nenhuma visita agendada.',
            )
          else
            ...vm.proximos.map(
              (a) => Card(
                child: ListTile(
                  leading: const Icon(Icons.pets_outlined),
                  title: Text('${a.pet} - ${a.servico}'),
                  subtitle: Text(Formatters.dateTime(a.dataHora)),
                  trailing: AgendamentoStatusChip(status: a.status),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Graficos calculados dos agendamentos e comprovantes; '
              'visitas canceladas nao entram nas contagens.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder compacto para grafico sem dados (altura fixa do cartao).
class _SemDados extends StatelessWidget {
  const _SemDados({required this.icon, required this.mensagem});

  final IconData icon;
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(mensagem, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cartao de grafico de barras com titulo, total do periodo e tooltip.
class _GraficoBarrasCard extends StatelessWidget {
  const _GraficoBarrasCard({
    required this.titulo,
    required this.subtitulo,
    required this.total,
    required this.pontos,
    required this.cor,
    required this.dinheiro,
  });

  final String titulo;
  final String subtitulo;
  final String total;
  final List<PeriodoPonto> pontos;
  final Color cor;
  final bool dinheiro;

  String _rotuloValor(double valor) =>
      dinheiro ? Formatters.money(valor) : '${valor.toInt()}';

  String _rotuloEixoY(double valor) {
    if (dinheiro && valor >= 1000) {
      return '${(valor / 1000).toStringAsFixed(0)}k';
    }
    return valor.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final maxValor = pontos.fold<double>(0, (m, p) => math.max(m, p.valor));
    final temDados = maxValor > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  total,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Text('Periodo: $subtitulo', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 16),
            if (!temDados)
              const SizedBox(
                height: 140,
                child: _SemDados(
                  icon: Icons.bar_chart_outlined,
                  mensagem: 'Sem dados neste periodo.',
                ),
              )
            else
              SizedBox(
                height: 210,
                child: BarChart(
                  BarChartData(
                    maxY: maxValor * 1.25,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false,
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 38,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              _rotuloEixoY(value),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            final rotulo = index >= 0 && index < pontos.length
                                ? pontos[index].rotulo
                                : '';
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                rotulo,
                                style: const TextStyle(fontSize: 10),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < pontos.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: pontos[i].valor,
                              width: 16,
                              color: cor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ],
                        ),
                    ],
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                            BarTooltipItem(
                              '${pontos[groupIndex].rotulo}\n${_rotuloValor(rod.toY)}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Cartao resumido de um servico no periodo (banho e tosa / retornos).
class _ServicoCard extends StatelessWidget {
  const _ServicoCard({
    required this.icon,
    required this.cor,
    required this.titulo,
    required this.valor,
    required this.subtitulo,
  });

  final IconData icon;
  final Color cor;
  final String titulo;
  final String valor;
  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: cor),
            const SizedBox(height: 8),
            Text(
              valor,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: cor,
              ),
            ),
            Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(subtitulo, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Grafico de pizza/donut com a distribuicao dos servicos no periodo.
class _DonutServicosCard extends StatelessWidget {
  const _DonutServicosCard({required this.distribuicao});

  final Map<String, int> distribuicao;

  @override
  Widget build(BuildContext context) {
    final total = distribuicao.values.fold<int>(0, (soma, v) => soma + v);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Distribuicao de servicos',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (total == 0)
              const SizedBox(
                height: 160,
                child: _SemDados(
                  icon: Icons.pie_chart_outline,
                  mensagem: 'Sem servicos neste periodo.',
                ),
              )
            else ...[
              SizedBox(
                height: 190,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 46,
                        sections: [
                          for (final entry in distribuicao.entries)
                            if (entry.value > 0)
                              PieChartSectionData(
                                value: entry.value.toDouble(),
                                color: _coresServicos[entry.key],
                                radius: 54,
                                showTitle: entry.value / total >= 0.08,
                                title:
                                    '${(entry.value / total * 100).round()}%',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$total',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Text('servicos', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final entry in distribuicao.entries)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _coresServicos[entry.key],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${entry.key}: ${entry.value} '
                          '(${(entry.value / total * 100).round()}%)',
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
