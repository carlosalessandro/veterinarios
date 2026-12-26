import '../../core/database/app_database.dart';
import '../../domain/entities/agendamento.dart';
import 'agendamento_datasource.dart';

/// SQL de agendamentos sobre o [AppDatabase] (SQLite ou PostgreSQL).
class AgendamentoDatasourceImpl implements AgendamentoDatasource {
  AgendamentoDatasourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<Agendamento>> fetchAll() async {
    final rows = await _db.query(
      'SELECT * FROM agendamentos ORDER BY data_hora',
    );
    return rows.map(Agendamento.fromMap).toList();
  }

  @override
  Future<int> insert(Agendamento agendamento) async {
    final map = agendamento.toMap()..remove('id');
    final columns = map.keys.join(', ');
    final placeholders = List.filled(map.length, '?').join(', ');
    return _db.insert(
      'INSERT INTO agendamentos ($columns) VALUES ($placeholders)',
      map.values.toList(),
    );
  }

  @override
  Future<void> update(Agendamento agendamento) async {
    final map = agendamento.toMap()..remove('id');
    final assignments = map.keys.map((k) => '$k = ?').join(', ');
    await _db.execute('UPDATE agendamentos SET $assignments WHERE id = ?', [
      ...map.values,
      agendamento.id,
    ]);
  }

  @override
  Future<void> updateStatus(int id, AgendamentoStatus status) => _db.execute(
    'UPDATE agendamentos SET status = ? WHERE id = ?',
    [status.name, id],
  );

  @override
  Future<void> delete(int id) =>
      _db.execute('DELETE FROM agendamentos WHERE id = ?', [id]);
}
