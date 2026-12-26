import 'package:flutter/foundation.dart';

import '../../domain/entities/cliente.dart';
import '../../domain/repositories/cliente_repository.dart';

/// ViewModel da tela de clientes: lista, busca, salvar e excluir.
class ClienteViewModel extends ChangeNotifier {
  ClienteViewModel(this._repository);

  final ClienteRepository _repository;

  List<Cliente> _clientes = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String _search = '';

  List<Cliente> get clientes => _clientes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _clientes = await _repository.getAll(search: _search);
    } catch (e) {
      _errorMessage = 'Erro ao carregar clientes.';
      debugPrint('ClienteViewModel.load: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String term) async {
    _search = term;
    await load();
  }

  Future<bool> save(Cliente cliente) async {
    try {
      await _repository.save(cliente);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar cliente. Verifique os dados.';
      debugPrint('ClienteViewModel.save: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> delete(int id) async {
    try {
      await _repository.delete(id);
      await load();
    } catch (e) {
      _errorMessage = 'Erro ao excluir cliente.';
      debugPrint('ClienteViewModel.delete: $e');
      notifyListeners();
    }
  }
}
