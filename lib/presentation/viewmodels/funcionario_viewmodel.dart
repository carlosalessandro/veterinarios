import 'package:flutter/foundation.dart';

import '../../domain/entities/funcionario.dart';
import '../../domain/repositories/funcionario_repository.dart';

/// ViewModel da tela de funcionarios: lista, busca, salvar e excluir.
class FuncionarioViewModel extends ChangeNotifier {
  FuncionarioViewModel(this._repository);

  final FuncionarioRepository _repository;

  List<Funcionario> _funcionarios = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String _search = '';

  List<Funcionario> get funcionarios => _funcionarios;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _funcionarios = await _repository.getAll(search: _search);
    } catch (e) {
      _errorMessage = 'Erro ao carregar funcionarios.';
      debugPrint('FuncionarioViewModel.load: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String term) async {
    _search = term;
    await load();
  }

  Future<bool> save(Funcionario funcionario) async {
    try {
      await _repository.save(funcionario);
      await load();
      return true;
    } catch (e) {
      // Ex.: e-mail duplicado (UNIQUE no banco).
      _errorMessage = 'Erro ao salvar funcionario. Verifique os dados.';
      debugPrint('FuncionarioViewModel.save: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> delete(int id) async {
    try {
      await _repository.delete(id);
      await load();
    } catch (e) {
      _errorMessage = 'Erro ao excluir funcionario.';
      debugPrint('FuncionarioViewModel.delete: $e');
      notifyListeners();
    }
  }
}
