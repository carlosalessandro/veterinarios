import 'package:flutter/foundation.dart';

import '../../data/services/estatisticas_service.dart';
import '../../domain/entities/agendamento.dart';
import '../../domain/entities/comprovante.dart';
import '../../domain/repositories/agendamento_repository.dart';
import '../../domain/repositories/cliente_repository.dart';
import '../../domain/repositories/comprovante_repository.dart';
import '../../domain/repositories/funcionario_repository.dart';

/// ViewModel do painel inicial: totais, proximas visitas e os dados
/// dos graficos (vendas, consultas, banho e tosa, retornos) por periodo
/// (semana/mes/ano), calculados pelo [EstatisticasService].
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(
    this._clienteRepository,
    this._funcionarioRepository,
    this._agendamentoRepository,
    this._comprovanteRepository,
  );

  final ClienteRepository _clienteRepository;
  final FuncionarioRepository _funcionarioRepository;
  final AgendamentoRepository _agendamentoRepository;
  final ComprovanteRepository _comprovanteRepository;

  int _totalClientes = 0;
  int _totalFuncionarios = 0;
  int _agendamentosHoje = 0;
  List<Agendamento> _proximos = const [];
  List<Agendamento> _todosAgendamentos = const [];
  List<Comprovante> _todosComprovantes = const [];
  PeriodoGrafico _periodo = PeriodoGrafico.mensal;
  bool _isLoading = false;
  String? _errorMessage;

  int get totalClientes => _totalClientes;
  int get totalFuncionarios => _totalFuncionarios;
  int get agendamentosHoje => _agendamentosHoje;
  List<Agendamento> get proximos => _proximos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PeriodoGrafico get periodo => _periodo;

  void definirPeriodo(PeriodoGrafico periodo) {
    if (_periodo == periodo) return;
    _periodo = periodo;
    notifyListeners();
  }

  // ---- Series dos graficos (recalculadas a cada leitura) -------------

  List<PeriodoPonto> get vendasPorPeriodo =>
      EstatisticasService.vendasPorPeriodo(
        _todosComprovantes,
        _periodo,
        DateTime.now(),
      );

  List<PeriodoPonto> get consultasPorPeriodo =>
      EstatisticasService.visitasPorPeriodo(
        _todosAgendamentos,
        'Consulta',
        _periodo,
        DateTime.now(),
      );

  int get banhoETosaNoPeriodo => EstatisticasService.totalServico(
    _todosAgendamentos,
    'Banho e Tosa',
    _periodo,
    DateTime.now(),
  );

  int get retornosNoPeriodo => EstatisticasService.totalServico(
    _todosAgendamentos,
    'Retorno',
    _periodo,
    DateTime.now(),
  );

  Map<String, int> get distribuicaoServicos =>
      EstatisticasService.distribuicaoServicos(
        _todosAgendamentos,
        _periodo,
        DateTime.now(),
      );

  double get totalVendasPeriodo =>
      vendasPorPeriodo.fold(0, (soma, p) => soma + p.valor);

  int get totalConsultasPeriodo =>
      consultasPorPeriodo.fold(0, (soma, p) => soma + p.valor.toInt());

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _clienteRepository.getAll(),
        _funcionarioRepository.getAll(),
        _agendamentoRepository.getAll(),
        _comprovanteRepository.getAll(),
      ]);
      _totalClientes = (results[0] as List).length;
      _totalFuncionarios = (results[1] as List).length;
      final todos = results[2] as List<Agendamento>;
      _todosAgendamentos = todos;
      _todosComprovantes = results[3] as List<Comprovante>;
      final now = DateTime.now();
      bool isToday(DateTime d) =>
          d.year == now.year && d.month == now.month && d.day == now.day;
      _agendamentosHoje = todos.where((a) => isToday(a.dataHora)).length;
      _proximos = todos
          .where(
            (a) =>
                !a.dataHora.isBefore(DateTime(now.year, now.month, now.day)) &&
                a.status != AgendamentoStatus.cancelado,
          )
          .take(5)
          .toList();
    } catch (e) {
      _errorMessage = 'Erro ao carregar o painel.';
      debugPrint('DashboardViewModel.load: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
