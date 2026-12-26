import 'package:flutter/foundation.dart';

import '../../domain/entities/agendamento.dart';
import '../../domain/entities/cliente.dart';
import '../../domain/entities/funcionario.dart';
import '../../domain/repositories/agendamento_repository.dart';
import '../../domain/repositories/cliente_repository.dart';
import '../../domain/repositories/funcionario_repository.dart';

/// ViewModel dos agendamentos. Alem das visitas, mantem clientes e
/// funcionarios carregados para montar os dropdowns do formulario
/// e resolver nomes na lista (sem a tela conhecer repositorios).
class AgendamentoViewModel extends ChangeNotifier {
  AgendamentoViewModel(
    this._agendamentoRepository,
    this._clienteRepository,
    this._funcionarioRepository,
  );

  final AgendamentoRepository _agendamentoRepository;
  final ClienteRepository _clienteRepository;
  final FuncionarioRepository _funcionarioRepository;

  List<Agendamento> _agendamentos = const [];
  List<Cliente> _clientes = const [];
  List<Funcionario> _funcionarios = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Agendamento> get agendamentos => _agendamentos;
  List<Cliente> get clientes => _clientes;
  List<Funcionario> get funcionarios => _funcionarios;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String clienteNome(int id) =>
      _clientes.where((c) => c.id == id).map((c) => c.nome).firstOrNull ??
      'Cliente removido';

  String funcionarioNome(int id) =>
      _funcionarios.where((f) => f.id == id).map((f) => f.nome).firstOrNull ??
      'Funcionario removido';

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _agendamentoRepository.getAll(),
        _clienteRepository.getAll(),
        _funcionarioRepository.getAll(),
      ]);
      _agendamentos = results[0] as List<Agendamento>;
      _clientes = results[1] as List<Cliente>;
      _funcionarios = results[2] as List<Funcionario>;
    } catch (e) {
      _errorMessage = 'Erro ao carregar agendamentos.';
      debugPrint('AgendamentoViewModel.load: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save(Agendamento agendamento) async {
    try {
      await _agendamentoRepository.save(agendamento);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar agendamento.';
      debugPrint('AgendamentoViewModel.save: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> updateStatus(int id, AgendamentoStatus status) async {
    try {
      await _agendamentoRepository.updateStatus(id, status);
      await load();
    } catch (e) {
      _errorMessage = 'Erro ao atualizar o agendamento.';
      debugPrint('AgendamentoViewModel.updateStatus: $e');
      notifyListeners();
    }
  }

  Future<void> delete(int id) async {
    try {
      await _agendamentoRepository.delete(id);
      await load();
    } catch (e) {
      _errorMessage = 'Erro ao excluir agendamento.';
      debugPrint('AgendamentoViewModel.delete: $e');
      notifyListeners();
    }
  }
}
