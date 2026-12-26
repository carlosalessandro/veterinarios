import '../../domain/entities/funcionario.dart';
import '../../domain/repositories/funcionario_repository.dart';
import '../datasources/funcionario_datasource.dart';

/// Regras de negocio de funcionarios + delegacao ao datasource.
class FuncionarioRepositoryImpl implements FuncionarioRepository {
  FuncionarioRepositoryImpl(this._datasource);

  final FuncionarioDatasource _datasource;

  @override
  Future<List<Funcionario>> getAll({String search = ''}) =>
      _datasource.fetchAll(search: search);

  @override
  Future<Funcionario?> getById(int id) => _datasource.fetchById(id);

  @override
  Future<Funcionario?> getByEmail(String email) =>
      _datasource.fetchByEmail(email.trim().toLowerCase());

  @override
  Future<Funcionario?> getByUsuario(String usuario) =>
      _datasource.fetchByUsuario(usuario.trim().toLowerCase());

  @override
  Future<Funcionario> save(Funcionario funcionario) async {
    final normalized = funcionario.copyWith(
      nome: funcionario.nome.trim(),
      telefone: funcionario.telefone.trim(),
      email: funcionario.email.trim().toLowerCase(),
      usuario: funcionario.usuario.trim().toLowerCase(),
    );
    // Usuario de login nao pode se repetir entre funcionarios.
    if (normalized.usuario.isNotEmpty) {
      final existente = await _datasource.fetchByUsuario(normalized.usuario);
      if (existente != null && existente.id != normalized.id) {
        throw StateError('Usuario ja esta em uso');
      }
    }
    if (normalized.isNew) {
      final id = await _datasource.insert(normalized);
      return normalized.copyWith(id: id);
    }
    await _datasource.update(normalized);
    return normalized;
  }

  @override
  Future<void> delete(int id) => _datasource.delete(id);
}
