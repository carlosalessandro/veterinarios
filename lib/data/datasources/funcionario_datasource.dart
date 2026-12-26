import '../../domain/entities/funcionario.dart';

/// Fonte de dados de funcionarios (SQL).
abstract class FuncionarioDatasource {
  Future<List<Funcionario>> fetchAll({String search = ''});
  Future<Funcionario?> fetchById(int id);
  Future<Funcionario?> fetchByEmail(String email);
  Future<Funcionario?> fetchByUsuario(String usuario);
  Future<int> insert(Funcionario funcionario);
  Future<void> update(Funcionario funcionario);
  Future<void> delete(int id);
}
