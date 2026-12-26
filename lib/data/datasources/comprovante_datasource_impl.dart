import '../../core/database/app_database.dart';
import '../../domain/entities/comprovante.dart';
import 'comprovante_datasource.dart';

/// SQL de comprovantes sobre o [AppDatabase] (SQLite ou PostgreSQL).
class ComprovanteDatasourceImpl implements ComprovanteDatasource {
  ComprovanteDatasourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<Comprovante>> fetchAll({int? clienteId}) async {
    final rows = clienteId == null
        ? await _db.query(
            'SELECT * FROM comprovantes ORDER BY data_pagamento DESC',
          )
        : await _db.query(
            'SELECT * FROM comprovantes WHERE cliente_id = ? '
            'ORDER BY data_pagamento DESC',
            [clienteId],
          );
    return rows.map(Comprovante.fromMap).toList();
  }

  @override
  Future<int> insert(Comprovante comprovante) async {
    final map = comprovante.toMap()..remove('id');
    final columns = map.keys.join(', ');
    final placeholders = List.filled(map.length, '?').join(', ');
    return _db.insert(
      'INSERT INTO comprovantes ($columns) VALUES ($placeholders)',
      map.values.toList(),
    );
  }

  @override
  Future<void> update(Comprovante comprovante) async {
    final map = comprovante.toMap()..remove('id');
    final assignments = map.keys.map((k) => '$k = ?').join(', ');
    await _db.execute('UPDATE comprovantes SET $assignments WHERE id = ?', [
      ...map.values,
      comprovante.id,
    ]);
  }

  @override
  Future<void> delete(int id) =>
      _db.execute('DELETE FROM comprovantes WHERE id = ?', [id]);
}
