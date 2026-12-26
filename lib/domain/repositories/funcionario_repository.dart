import '../entities/funcionario.dart';

/// Contrato de acesso a funcionarios.
abstract class FuncionarioRepository {
  Future<List<Funcionario>> getAll({String search = ''});
  Future<Funcionario?> getById(int id);
  Future<Funcionario?> getByEmail(String email);
  Future<Funcionario?> getByUsuario(String usuario);

  /// Insere (id null) ou atualiza (id preenchido). Retorna a entidade salva.
  Future<Funcionario> save(Funcionario funcionario);

  Future<void> delete(int id);
}
