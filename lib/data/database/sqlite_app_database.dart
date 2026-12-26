import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/database/app_database.dart';

/// Banco de DESENVOLVIMENTO: SQLite em arquivo local no dispositivo.
/// No desktop (Windows/Linux/macOS) usa a fabrica FFI para funcionar.
class SqliteAppDatabase implements AppDatabase {
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final path = p.join(await getDatabasesPath(), 'veterinario.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: (db, _) async => _createTables(db),
      onUpgrade: (db, oldVersion, _) async {
        if (oldVersion < 2) await _upgradeToV2(db);
        if (oldVersion < 3) await _upgradeToV3(db);
      },
    );
  }

  @override
  Future<void> initialize() async {
    final db = await _database;
    await _ensureSchema(db);
    await _seedIfEmpty(db);
  }

  /// Auto-cura do schema: garante tabelas e a coluna `usuario`.
  /// Necessario porque um banco pode existir carimbado na versao
  /// atual sem ter as tabelas (ex.: primeira abertura interrompida
  /// no aparelho), caso em que onCreate/onUpgrade nao rodam de novo.
  Future<void> _ensureSchema(Database db) async {
    await _createTables(db); // CREATE TABLE IF NOT EXISTS (idempotente)
    final colunas = await db.rawQuery('PRAGMA table_info(funcionarios)');
    final temUsuario = colunas.any((c) => c['name'] == 'usuario');
    if (!temUsuario) await _upgradeToV2(db);
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS clientes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL,
        cpf TEXT NOT NULL DEFAULT '',
        endereco TEXT NOT NULL DEFAULT ''
      )''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS funcionarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        cargo TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        usuario TEXT NOT NULL DEFAULT '',
        senha TEXT NOT NULL,
        ativo INTEGER NOT NULL DEFAULT 1
      )''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS agendamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente_id INTEGER NOT NULL REFERENCES clientes(id) ON DELETE CASCADE,
        funcionario_id INTEGER NOT NULL REFERENCES funcionarios(id) ON DELETE CASCADE,
        pet TEXT NOT NULL,
        servico TEXT NOT NULL,
        data_hora TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'agendado',
        observacoes TEXT NOT NULL DEFAULT ''
      )''');
    await db.execute(_comprovantesDdl);
  }

  static const String _comprovantesDdl = '''
      CREATE TABLE IF NOT EXISTS comprovantes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente_id INTEGER NOT NULL REFERENCES clientes(id) ON DELETE CASCADE,
        funcionario_id INTEGER REFERENCES funcionarios(id) ON DELETE SET NULL,
        agendamento_id INTEGER REFERENCES agendamentos(id) ON DELETE SET NULL,
        pet TEXT NOT NULL DEFAULT '',
        servico TEXT NOT NULL,
        valor REAL NOT NULL,
        forma_pagamento TEXT NOT NULL,
        data_pagamento TEXT NOT NULL,
        observacoes TEXT NOT NULL DEFAULT ''
      )''';

  /// v1 -> v2: coluna `usuario` (login sem e-mail), preenchida a partir
  /// do prefixo do e-mail existente; o admin passa a ser admin/admin123.
  Future<void> _upgradeToV2(Database db) async {
    await db.execute(
      "ALTER TABLE funcionarios ADD COLUMN usuario TEXT NOT NULL DEFAULT ''",
    );
    await db.execute(
      "UPDATE funcionarios SET usuario = substr(email, 1, instr(email, '@') - 1) "
      "WHERE usuario = ''",
    );
    await db.execute(
      "UPDATE funcionarios SET senha = 'admin123' WHERE usuario = 'admin'",
    );
  }

  /// v2 -> v3: tabela de comprovantes/recibos.
  Future<void> _upgradeToV3(Database db) async {
    await db.execute(_comprovantesDdl);
  }

  /// Usuario padrao de primeiro acesso + dados de demonstracao.
  Future<void> _seedIfEmpty(Database db) async {
    final total =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM funcionarios'),
        ) ??
        0;
    if (total > 0) return;

    await db.insert('funcionarios', {
      'nome': 'Administrador',
      'cargo': 'Administrador',
      'telefone': '(00) 00000-0000',
      'email': 'admin@veterinario.com',
      'usuario': 'admin',
      'senha': 'admin123',
      'ativo': 1,
    });
    await db.insert('funcionarios', {
      'nome': 'Dra. Maria Silva',
      'cargo': 'Veterinario',
      'telefone': '(11) 98888-0001',
      'email': 'maria@veterinario.com',
      'usuario': 'maria',
      'senha': '123456',
      'ativo': 1,
    });
    await db.insert('clientes', {
      'nome': 'Joao Pereira',
      'telefone': '(11) 97777-0002',
      'email': 'joao.pereira@email.com',
      'cpf': '',
      'endereco': 'Rua das Flores, 123',
    });
  }

  @override
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> arguments = const [],
  ]) async {
    final db = await _database;
    return db.rawQuery(sql, arguments);
  }

  @override
  Future<int> insert(String sql, [List<Object?> arguments = const []]) async {
    final db = await _database;
    return db.rawInsert(sql, arguments);
  }

  @override
  Future<void> execute(String sql, [List<Object?> arguments = const []]) async {
    final db = await _database;
    await db.execute(sql, arguments);
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
