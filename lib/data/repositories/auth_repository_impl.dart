import '../../domain/entities/funcionario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/funcionario_datasource.dart';

/// Valida credenciais contra os funcionarios cadastrados.
/// (Trocar por hash de senha e login no servidor e evolucao futura:
/// basta mudar esta classe, a tela e a ViewModel nao mudam.)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._funcionarioDatasource);

  final FuncionarioDatasource _funcionarioDatasource;

  @override
  Future<Funcionario?> login(String usuario, String senha) async {
    final identificador = usuario.trim().toLowerCase();
    // Principal: nome de usuario (ex.: admin). Alternativa: e-mail,
    // para funcionarios cadastrados antes do campo usuario.
    var funcionario = await _funcionarioDatasource.fetchByUsuario(
      identificador,
    );
    funcionario ??= await _funcionarioDatasource.fetchByEmail(identificador);
    if (funcionario == null || !funcionario.ativo) return null;
    if (funcionario.senha != senha) return null;
    return funcionario;
  }
}
