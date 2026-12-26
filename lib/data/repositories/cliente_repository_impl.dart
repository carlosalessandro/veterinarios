import '../../domain/entities/cliente.dart';
import '../../domain/repositories/cliente_repository.dart';
import '../datasources/cliente_datasource.dart';

/// Regras de negocio de clientes + delegacao ao datasource.
class ClienteRepositoryImpl implements ClienteRepository {
  ClienteRepositoryImpl(this._datasource);

  final ClienteDatasource _datasource;

  @override
  Future<List<Cliente>> getAll({String search = ''}) =>
      _datasource.fetchAll(search: search);

  @override
  Future<Cliente?> getById(int id) => _datasource.fetchById(id);

  @override
  Future<Cliente> save(Cliente cliente) async {
    final normalized = cliente.copyWith(
      nome: cliente.nome.trim(),
      telefone: cliente.telefone.trim(),
      email: cliente.email.trim().toLowerCase(),
      cpf: cliente.cpf.trim(),
      endereco: cliente.endereco.trim(),
    );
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
