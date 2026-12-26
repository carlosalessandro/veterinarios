import '../entities/funcionario.dart';

/// Contrato de autenticacao (login). Separado do CRUD de funcionarios
/// porque a responsabilidade e outra: validar credenciais e sessao.
abstract class AuthRepository {
  /// Retorna o funcionario se usuario/e-mail + senha conferem
  /// e ele esta ativo. O identificador principal e o usuario
  /// (ex.: `admin`); o e-mail e aceito como alternativa.
  Future<Funcionario?> login(String usuario, String senha);
}
