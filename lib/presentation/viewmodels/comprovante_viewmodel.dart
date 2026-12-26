import 'package:flutter/foundation.dart';

import '../../domain/entities/agendamento.dart';
import '../../domain/entities/cliente.dart';
import '../../domain/entities/comprovante.dart';
import '../../domain/entities/funcionario.dart';
import '../../domain/repositories/agendamento_repository.dart';
import '../../domain/repositories/cliente_repository.dart';
import '../../domain/repositories/comprovante_repository.dart';
import '../../domain/repositories/funcionario_repository.dart';

/// ViewModel dos comprovantes/recibos. Alem dos recibos, mantem clientes,
/// funcionarios e agendamentos para o formulario (dropdowns) e para
/// resolver nomes na lista e no detalhe.
class ComprovanteViewModel extends ChangeNotifier {
  ComprovanteViewModel(
    this._comprovanteRepository,
    this._clienteRepository,
    this._funcionarioRepository,
    this._agendamentoRepository,
  );

  final ComprovanteRepository _comprovanteRepository;
  final ClienteRepository _clienteRepository;
  final FuncionarioRepository _funcionarioRepository;
  final AgendamentoRepository _agendamentoRepository;

  List<Comprovante> _comprovantes = const [];
  List<Cliente> _clientes = const [];
  List<Funcionario> _funcionarios = const [];
  List<Agendamento> _agendamentos = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Comprovante> get comprovantes => _comprovantes;
  List<Cliente> get clientes => _clientes;
  List<Funcionario> get funcionarios => _funcionarios;
  List<Agendamento> get agendamentos => _agendamentos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String clienteNome(int id) =>
      _clientes.where((c) => c.id == id).map((c) => c.nome).firstOrNull ??
      'Cliente removido';

  String funcionarioNome(int? id) =>
      _funcionarios.where((f) => f.id == id).map((f) => f.nome).firstOrNull ??
      '-';

  /// Visitas do cliente selecionado (para vincular o recibo ao servico).
  List<Agendamento> agendamentosDoCliente(int? clienteId) =>
      _agendamentos.where((a) => a.clienteId == clienteId).toList();

  double get totalRecebido => _comprovantes.fold(0, (sum, c) => sum + c.valor);

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _comprovanteRepository.getAll(),
        _clienteRepository.getAll(),
        _funcionarioRepository.getAll(),
        _agendamentoRepository.getAll(),
      ]);
      _comprovantes = results[0] as List<Comprovante>;
      _clientes = results[1] as List<Cliente>;
      _funcionarios = results[2] as List<Funcionario>;
      _agendamentos = results[3] as List<Agendamento>;
    } catch (e) {
      _errorMessage = 'Erro ao carregar comprovantes.';
      debugPrint('ComprovanteViewModel.load: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save(Comprovante comprovante) async {
    try {
      await _comprovanteRepository.save(comprovante);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao gerar o comprovante.';
      debugPrint('ComprovanteViewModel.save: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> delete(int id) async {
    try {
      await _comprovanteRepository.delete(id);
      await load();
    } catch (e) {
      _errorMessage = 'Erro ao excluir comprovante.';
      debugPrint('ComprovanteViewModel.delete: $e');
      notifyListeners();
    }
  }
}
