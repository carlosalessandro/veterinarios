import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:veterinario/data/database/sqlite_app_database.dart';
import 'package:veterinario/data/datasources/funcionario_datasource_impl.dart';
import 'package:veterinario/data/repositories/auth_repository_impl.dart';

/// Reproduz o erro visto no aparelho real:
/// "no such table: funcionarios" ao abrir um banco ja carimbado
/// na versao 3, mas sem nenhuma tabela (primeira abertura
/// interrompida). O initialize deve se autocurar.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String path;

  Future<void> apagarBanco() async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'veterinario.db');
  });

  tearDown(() async {
    await apagarBanco();
  });

  test('banco v3 carimbado sem tabelas e recuperado no initialize', () async {
    // Cria o arquivo carimbado na v3, sem rodar onCreate (sem tabelas).
    final raw = await openDatabase(path, version: 3);
    await raw.close();

    final db = SqliteAppDatabase();
    await db.initialize(); // nao deve lancar "no such table"

    final auth = AuthRepositoryImpl(FuncionarioDatasourceImpl(db));
    final admin = await auth.login('admin', 'admin123');
    expect(admin, isNotNull);
    expect(admin!.usuario, 'admin');

    await db.close();
  });

  test(
    'banco parcial (so clientes, sem coluna usuario) e completado',
    () async {
      final raw = await openDatabase(path, version: 3);
      await raw.execute('''
      CREATE TABLE clientes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL,
        cpf TEXT NOT NULL DEFAULT '',
        endereco TEXT NOT NULL DEFAULT ''
      )''');
      // funcionarios em formato antigo (v1, sem a coluna usuario),
      // com um usuario ja cadastrado que nao pode ser perdido.
      await raw.execute('''
      CREATE TABLE funcionarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        cargo TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        senha TEXT NOT NULL,
        ativo INTEGER NOT NULL DEFAULT 1
      )''');
      await raw.insert('funcionarios', {
        'nome': 'Usuario Antigo',
        'cargo': 'Atendente',
        'telefone': '11999990000',
        'email': 'antigo@veterinario.com',
        'senha': '123456',
        'ativo': 1,
      });
      await raw.close();

      final db = SqliteAppDatabase();
      await db.initialize();

      final auth = AuthRepositoryImpl(FuncionarioDatasourceImpl(db));
      // Usuario antigo continua entrando (agora pela coluna usuario
      // preenchida a partir do prefixo do e-mail).
      expect(await auth.login('antigo', '123456'), isNotNull);
      // E o admin padrao so e criado se a tabela estiver vazia:
      // como ja havia funcionario, o seed nao duplica a base.
      expect(await auth.login('admin', 'admin123'), isNull);

      await db.close();
    },
  );
}
