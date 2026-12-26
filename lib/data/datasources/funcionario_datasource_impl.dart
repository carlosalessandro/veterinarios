import '../../core/database/app_database.dart';
import '../../domain/entities/funcionario.dart';
import 'funcionario_datasource.dart';

/// SQL de funcionarios sobre o [AppDatabase] (SQLite ou PostgreSQL).
class FuncionarioDatasourceImpl implements FuncionarioDatasource {
  FuncionarioDatasourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<Funcionario>> fetchAll({String search = ''}) async {
    final term = search.trim();
    final rows = term.isEmpty
        ? await _db.query('SELECT * FROM funcionarios ORDER BY nome')
        : await _db.query(
            'SELECT * FROM funcionarios WHERE nome LIKE ? OR email LIKE ? '
            'ORDER BY nome',
            ['%$term%', '%$term%'],
          );
    return rows.map(Funcionario.fromMap).toList();
  }

  @override
  Future<Funcionario?> fetchById(int id) async {
    final rows = await _db.query(
      'SELECT * FROM funcionarios WHERE id = ? LIMIT 1',
      [id],
    );
    return rows.isEmpty ? null : Funcionario.fromMap(rows.first);
  }

  @override
  Future<Funcionario?> fetchByEmail(String email) async {
    final rows = await _db.query(
      'SELECT * FROM funcionarios WHERE email = ? LIMIT 1',
      [email],
    );
    return rows.isEmpty ? null : Funcionario.fromMap(rows.first);
  }

  @override
  Future<Funcionario?> fetchByUsuario(String usuario) async {
    final rows = await _db.query(
      'SELECT * FROM funcionarios WHERE usuario = ? LIMIT 1',
      [usuario],
    );
    return rows.isEmpty ? null : Funcionario.fromMap(rows.first);
  }

  @override
  Future<int> insert(Funcionario funcionario) async {
    final map = funcionario.toMap()..remove('id');
    final columns = map.keys.join(', ');
    final placeholders = List.filled(map.length, '?').join(', ');
    return _db.insert(
      'INSERT INTO funcionarios ($columns) VALUES ($placeholders)',
      map.values.toList(),
    );
  }

  @override
  Future<void> update(Funcionario funcionario) async {
    final map = funcionario.toMap()..remove('id');
    final assignments = map.keys.map((k) => '$k = ?').join(', ');
    await _db.execute('UPDATE funcionarios SET $assignments WHERE id = ?', [
      ...map.values,
      funcionario.id,
    ]);
  }

  @override
  Future<void> delete(int id) =>
      _db.execute('DELETE FROM funcionarios WHERE id = ?', [id]);
}
