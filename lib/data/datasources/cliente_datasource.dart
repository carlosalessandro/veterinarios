import '../../domain/entities/cliente.dart';

/// Fonte de dados de clientes (SQL). Implementacao unica sobre
/// [AppDatabase]: funciona no SQLite (dev) e no PostgreSQL (prod).
abstract class ClienteDatasource {
  Future<List<Cliente>> fetchAll({String search = ''});
  Future<Cliente?> fetchById(int id);
  Future<int> insert(Cliente cliente);
  Future<void> update(Cliente cliente);
  Future<void> delete(int id);
}
