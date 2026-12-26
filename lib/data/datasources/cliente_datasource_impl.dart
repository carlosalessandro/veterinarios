import '../../core/database/app_database.dart';
import '../../domain/entities/cliente.dart';
import 'cliente_datasource.dart';

/// SQL de clientes sobre o [AppDatabase] (SQLite ou PostgreSQL).
class ClienteDatasourceImpl implements ClienteDatasource {
  ClienteDatasourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<Cliente>> fetchAll({String search = ''}) async {
    final term = search.trim();
    final rows = term.isEmpty
        ? await _db.query('SELECT * FROM clientes ORDER BY nome')
        : await _db.query(
            'SELECT * FROM clientes WHERE nome LIKE ? OR email LIKE ? '
            'ORDER BY nome',
            ['%$term%', '%$term%'],
          );
    return rows.map(Cliente.fromMap).toList();
  }

  @override
  Future<Cliente?> fetchById(int id) async {
    final rows = await _db.query(
      'SELECT * FROM clientes WHERE id = ? LIMIT 1',
      [id],
    );
    return rows.isEmpty ? null : Cliente.fromMap(rows.first);
  }

  @override
  Future<int> insert(Cliente cliente) async {
    final map = cliente.toMap()..remove('id');
    final columns = map.keys.join(', ');
    final placeholders = List.filled(map.length, '?').join(', ');
    return _db.insert(
      'INSERT INTO clientes ($columns) VALUES ($placeholders)',
      map.values.toList(),
    );
  }

  @override
  Future<void> update(Cliente cliente) async {
    final map = cliente.toMap()..remove('id');
    final assignments = map.keys.map((k) => '$k = ?').join(', ');
    await _db.execute('UPDATE clientes SET $assignments WHERE id = ?', [
      ...map.values,
      cliente.id,
    ]);
  }

  @override
  Future<void> delete(int id) =>
      _db.execute('DELETE FROM clientes WHERE id = ?', [id]);
}
