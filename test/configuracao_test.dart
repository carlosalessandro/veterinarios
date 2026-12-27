import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/core/database/app_database.dart';
import 'package:veterinario/core/di/app_dependencies.dart';
import 'package:veterinario/data/datasources/raca_datasource_impl.dart';
import 'package:veterinario/data/repositories/raca_repository_impl.dart';
import 'package:veterinario/data/services/ollama_vision_service.dart';
import 'package:veterinario/presentation/views/config/configuracao_page.dart';

import 'fakes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veterinario/core/config/app_environment.dart';
import 'package:veterinario/core/config/database_config.dart';
import 'package:veterinario/core/utils/postgres_connection_string.dart';
import 'package:veterinario/data/services/database_config_store.dart';
import 'package:veterinario/data/services/postgres_connection_tester.dart';
import 'package:veterinario/presentation/viewmodels/configuracao_viewmodel.dart';

class _FakeTester implements PostgresConnectionTester {
  String? ultimoTeste;
  bool falhar = false;

  @override
  Future<String> testar(String connectionString) async {
    ultimoTeste = connectionString;
    if (falhar) throw ConexaoException('Servidor recusou a conexao');
    return 'Conectado ao banco "veterinario" (PostgreSQL 16).';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DatabaseConfigStore', () {
    test('salva e recarrega PostgreSQL com connection string', () async {
      SharedPreferences.setMockInitialValues({});
      final store = DatabaseConfigStore();
      expect(await store.load(), isNull);

      await store.save(
        const DatabaseConfig(
          type: AppDatabaseType.postgres,
          postgresConnectionString: 'postgresql://u:p@h:5432/db',
        ),
      );
      final carregada = await store.load();
      expect(carregada!.type, AppDatabaseType.postgres);
      expect(carregada.postgresConnectionString, 'postgresql://u:p@h:5432/db');

      await store.clear();
      expect(await store.load(), isNull);
    });

    test('salvar SQLite limpa a connection string', () async {
      SharedPreferences.setMockInitialValues({
        'db_tipo': 'postgres',
        'db_pg_connection_string': 'postgresql://u:p@h/db',
      });
      final store = DatabaseConfigStore();
      await store.save(const DatabaseConfig(type: AppDatabaseType.sqlite));
      final carregada = await store.load();
      expect(carregada!.type, AppDatabaseType.sqlite);
      expect(carregada.postgresConnectionString, '');
    });

    test('normalizar remove channel_binding (string do Neon)', () {
      const neon =
          'postgresql://neondb_owner:npg_xxx@ep-pooler.aws.neon.tech/neondb'
          '?sslmode=require&channel_binding=require';
      final normalizada = PostgresConnectionString.normalizar(neon);
      expect(normalizada, isNot(contains('channel_binding')));
      expect(normalizada, contains('sslmode=require'));
      final uri = Uri.parse(normalizada);
      expect(uri.userInfo, 'neondb_owner:npg_xxx');
      expect(uri.host, 'ep-pooler.aws.neon.tech');
      expect(uri.path, '/neondb');
    });

    test('descricao mascara a senha', () {
      const config = DatabaseConfig(
        type: AppDatabaseType.postgres,
        postgresConnectionString:
            'postgresql://vet_app:segredo@db.exemplo.com:5433/veterinario',
      );
      expect(config.descricaoMascarada, contains('vet_app:***@'));
      expect(config.descricaoMascarada, isNot(contains('segredo')));
    });
  });

  group('ConfiguracaoViewModel', () {
    Future<ConfiguracaoViewModel> criarVm(_FakeTester tester) async {
      SharedPreferences.setMockInitialValues({});
      return ConfiguracaoViewModel(
        store: DatabaseConfigStore(),
        tester: tester,
        inicial: const DatabaseConfig(type: AppDatabaseType.sqlite),
      );
    }

    test('valida connection string antes de salvar/testar', () async {
      final vm = await criarVm(_FakeTester());
      vm.definirTipo(AppDatabaseType.postgres);
      vm.definirConnectionString('isso-nao-e-uri');

      expect(await vm.salvar(), isFalse);
      expect(vm.mensagem, contains('Connection string invalida'));
      expect(await vm.testarConexao(), isFalse);
    });

    test('testa conexao valida via testador injetado', () async {
      final tester = _FakeTester();
      final vm = await criarVm(tester);
      vm.definirTipo(AppDatabaseType.postgres);
      vm.definirConnectionString('postgresql://u:p@h:5432/db');

      expect(await vm.testarConexao(), isTrue);
      expect(tester.ultimoTeste, 'postgresql://u:p@h:5432/db');
      expect(vm.mensagem, contains('Conectado ao banco'));
      expect(vm.mensagemEhErro, isFalse);
    });

    test('salvar persiste e limpar remove', () async {
      final vm = await criarVm(_FakeTester());
      vm.definirTipo(AppDatabaseType.postgres);
      vm.definirConnectionString('postgresql://u:p@h:5432/db');

      expect(await vm.salvar(), isTrue);
      expect(vm.temConfigSalva, isTrue);

      await vm.limparSalva();
      expect(vm.temConfigSalva, isFalse);
      expect(await DatabaseConfigStore().load(), isNull);
    });
  });

  // Regressao: campo de senha (obscure) multiline quebrava a tela
  // Configuracoes no assert do TextFormField ao selecionar Postgres.
  testWidgets('tela de configuracoes com PostgreSQL nao quebra', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final funcionarios = FakeFuncionarioRepository();
    final deps = AppDependencies(
      environment: const AppEnvironment(databaseType: AppDatabaseType.postgres),
      databaseConfig: const DatabaseConfig(
        type: AppDatabaseType.postgres,
        postgresConnectionString: 'postgresql://u:p@h:5432/db',
      ),
      postgresConnectionTester: _FakeTester(),
      ollamaVisionService: OllamaVisionService(),
      database: _FakeDatabase(),
      clienteRepository: FakeClienteRepository(),
      funcionarioRepository: funcionarios,
      agendamentoRepository: FakeAgendamentoRepository(),
      comprovanteRepository: FakeComprovanteRepository(),
      racaRepository: RacaRepositoryImpl(RacaDatasourceImpl()),
      authRepository: FakeAuthRepository(funcionarios),
    );

    await tester.pumpWidget(
      MaterialApp(home: ConfiguracaoPage(dependencies: deps)),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Connection string do PostgreSQL'), findsOneWidget);
    expect(find.text('Testar conexao'), findsOneWidget);
    expect(find.text('Salvar e reiniciar'), findsOneWidget);
  });
}

class _FakeDatabase implements AppDatabase {
  @override
  Future<void> initialize() async {}
  @override
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [];
  @override
  Future<int> insert(String sql, [List<Object?> arguments = const []]) async =>
      0;
  @override
  Future<void> execute(
    String sql, [
    List<Object?> arguments = const [],
  ]) async {}
  @override
  Future<void> close() async {}
}
