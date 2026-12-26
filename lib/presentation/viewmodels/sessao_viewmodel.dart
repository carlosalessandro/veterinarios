import 'package:flutter/foundation.dart';

import '../../domain/entities/funcionario.dart';
import '../../domain/repositories/auth_repository.dart';

/// ViewModel da sessao: usuario logado + tentativa de login.
/// E a unica ViewModel global do app (registrada na raiz, em app.dart).
class SessaoViewModel extends ChangeNotifier {
  SessaoViewModel(this._authRepository);

  final AuthRepository _authRepository;

  Funcionario? _usuarioLogado;
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;

  Funcionario? get usuarioLogado => _usuarioLogado;
  bool get isLoggedIn => _usuarioLogado != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get obscurePassword => _obscurePassword;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  /// Retorna true se o login foi aceito.
  Future<bool> login(String usuario, String senha) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _usuarioLogado = await _authRepository.login(usuario, senha);
      if (_usuarioLogado == null) {
        _errorMessage = 'Usuario ou senha invalidos';
      }
    } catch (e) {
      _errorMessage = 'Erro ao conectar ao banco de dados.';
      debugPrint('Login: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return _usuarioLogado != null;
  }

  void logout() {
    _usuarioLogado = null;
    _errorMessage = null;
    notifyListeners();
  }
}
