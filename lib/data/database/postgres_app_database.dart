import 'package:postgres/postgres.dart';

import '../../core/config/app_environment.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/postgres_connection_string.dart';

/// Banco de PRODUCAO: PostgreSQL remoto.
///
/// Traduz os placeholders `?` (padrao unico do app) para `$1, $2...`
/// exigidos pelo driver, e o INSERT ganha `RETURNING id` para devolver
/// a chave gerada, igual ao SQLite.
///
/// AVISO: conectar o app direto ao PostgreSQL expoe a credencial do
/// banco no dispositivo. Em producao real, o ideal e um backend
/// (API) entre o app e o banco — basta criar um novo AppDatabase
/// (ex.: ApiAppDatabase) e trocar no AppDependencies, sem mudar
/// telas, ViewModels ou repositorios.
class PostgresAppDatabase implements AppDatabase {
  PostgresAppDatabase(this._env);

  final AppEnvironment _env;
  Connection? _connection;

  Future<Connection> get _conn async {
    if (_connection != null) return _connection!;
    // Connection string completa (tela Configuracoes/compilacao)
    // tem prioridade sobre os campos host/porta/usuario separados.
    final connStr = _env.postgresConnectionString.trim();
    _connection = connStr.isNotEmpty
        ? await Connection.openFromUrl(
            PostgresConnectionString.normalizar(connStr),
          )
        : await Connection.open(
            Endpoint(
              host: _env.postgresHost,
              port: _env.postgresPort,
              database: _env.postgresDatabase,
              username: _env.postgresUser,
              password: _env.postgresPassword,
            ),
          );
    return _connection!;
  }

  @override
  Future<void> initialize() async {
    final conn = await _conn;
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS clientes (
        id SERIAL PRIMARY KEY,
        nome TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL,
        cpf TEXT NOT NULL DEFAULT '',
        endereco TEXT NOT NULL DEFAULT ''
      )''');
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS funcionarios (
        id SERIAL PRIMARY KEY,
        nome TEXT NOT NULL,
        cargo TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        usuario TEXT NOT NULL DEFAULT '',
        senha TEXT NOT NULL,
        ativo INTEGER NOT NULL DEFAULT 1
      )''');
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS agendamentos (
        id SERIAL PRIMARY KEY,
        cliente_id INTEGER NOT NULL REFERENCES clientes(id) ON DELETE CASCADE,
        funcionario_id INTEGER NOT NULL REFERENCES funcionarios(id) ON DELETE CASCADE,
        pet TEXT NOT NULL,
        servico TEXT NOT NULL,
        data_hora TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'agendado',
        observacoes TEXT NOT NULL DEFAULT ''
      )''');
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS comprovantes (
        id SERIAL PRIMARY KEY,
        cliente_id INTEGER NOT NULL REFERENCES clientes(id) ON DELETE CASCADE,
        funcionario_id INTEGER REFERENCES funcionarios(id) ON DELETE SET NULL,
        agendamento_id INTEGER REFERENCES agendamentos(id) ON DELETE SET NULL,
        pet TEXT NOT NULL DEFAULT '',
        servico TEXT NOT NULL,
        valor DOUBLE PRECISION NOT NULL,
        forma_pagamento TEXT NOT NULL,
        data_pagamento TEXT NOT NULL,
        observacoes TEXT NOT NULL DEFAULT ''
      )''');
    await _migrateUsuarioColumn(conn);
    await _seedIfEmpty(conn);
  }

  /// Bancos antigos (sem a coluna `usuario`): adiciona a coluna,
  /// preenche com o prefixo do e-mail e define admin/admin123.
  /// Roda uma unica vez — nas proximas aberturas a coluna ja existe.
  Future<void> _migrateUsuarioColumn(Connection conn) async {
    final existing = await conn.execute(
      Sql.named(
        "SELECT 1 FROM information_schema.columns "
        "WHERE table_name = @table AND column_name = @column",
      ),
      parameters: {'table': 'funcionarios', 'column': 'usuario'},
    );
    if (existing.isNotEmpty) return;
    await conn.execute(
      "ALTER TABLE funcionarios ADD COLUMN usuario TEXT NOT NULL DEFAULT ''",
    );
    await conn.execute(
      "UPDATE funcionarios SET usuario = split_part(email, '@', 1) "
      "WHERE usuario = ''",
    );
    await conn.execute(
      "UPDATE funcionarios SET senha = 'admin123' WHERE usuario = 'admin'",
    );
  }

  Future<void> _seedIfEmpty(Connection conn) async {
    final rows = await conn.execute(
      'SELECT COUNT(*) AS total FROM funcionarios',
    );
    final total = (rows.first.toColumnMap()['total'] as num?)?.toInt() ?? 0;
    if (total > 0) return;

    await _insertSeed(
      conn,
      nome: 'Administrador',
      cargo: 'Administrador',
      email: 'admin@veterinario.com',
      usuario: 'admin',
      senha: 'admin123',
    );
    await _insertSeed(
      conn,
      nome: 'Dra. Maria Silva',
      cargo: 'Veterinario',
      email: 'maria@veterinario.com',
      usuario: 'maria',
      senha: '123456',
    );
    await conn.execute(
      Sql.named(
        'INSERT INTO clientes (nome, telefone, email, cpf, endereco) '
        'VALUES (@nome, @telefone, @email, @cpf, @endereco)',
      ),
      parameters: {
        'nome': 'Joao Pereira',
        'telefone': '(11) 97777-0002',
        'email': 'joao.pereira@email.com',
        'cpf': '',
        'endereco': 'Rua das Flores, 123',
      },
    );
  }

  Future<void> _insertSeed(
    Connection conn, {
    required String nome,
    required String cargo,
    required String email,
    required String usuario,
    required String senha,
  }) {
    return conn.execute(
      Sql.named(
        'INSERT INTO funcionarios '
        '(nome, cargo, telefone, email, usuario, senha, ativo) '
        'VALUES (@nome, @cargo, @telefone, @email, @usuario, @senha, @ativo)',
      ),
      parameters: {
        'nome': nome,
        'cargo': cargo,
        'telefone': '(00) 00000-0000',
        'email': email,
        'usuario': usuario,
        'senha': senha,
        'ativo': 1,
      },
    );
  }

  /// `?` -> `$1, $2...`
  String _translate(String sql) {
    var i = 0;
    return sql.replaceAllMapped('?', (_) => '\$${++i}');
  }

  @override
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> arguments = const [],
  ]) async {
    final conn = await _conn;
    final translated = _translate(sql);
    final result = arguments.isEmpty
        ? await conn.execute(translated)
        : await conn.execute(translated, parameters: arguments);
    return result
        .map((row) => row.toColumnMap().cast<String, Object?>())
        .toList();
  }

  @override
  Future<int> insert(String sql, [List<Object?> arguments = const []]) async {
    final conn = await _conn;
    final translated = '${_translate(sql)} RETURNING id';
    final result = arguments.isEmpty
        ? await conn.execute(translated)
        : await conn.execute(translated, parameters: arguments);
    return (result.first[0] as num).toInt();
  }

  @override
  Future<void> execute(String sql, [List<Object?> arguments = const []]) async {
    final conn = await _conn;
    final translated = _translate(sql);
    if (arguments.isEmpty) {
      await conn.execute(translated);
    } else {
      await conn.execute(translated, parameters: arguments);
    }
  }

  @override
  Future<void> close() async {
    await _connection?.close();
    _connection = null;
  }
}
