import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinario/core/config/app_environment.dart';
import 'package:veterinario/core/config/database_config.dart';
import 'package:veterinario/core/di/postgres_tester_factory.dart';
import 'package:veterinario/core/database/app_database.dart';
import 'package:veterinario/core/di/app_dependencies.dart';
import 'package:veterinario/data/datasources/raca_datasource_impl.dart';
import 'package:veterinario/data/repositories/raca_repository_impl.dart';
import 'package:veterinario/data/services/ollama_vision_service.dart';
import 'package:veterinario/presentation/viewmodels/sessao_viewmodel.dart';
import 'package:veterinario/presentation/views/login/login_page.dart';

import 'fakes.dart';

/// Banco fake: a tela de login nao toca nele, so satisfaz o tipo.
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

void main() {
  testWidgets('login valido entra na tela inicial com menu lateral', (
    tester,
  ) async {
    final funcionarios = FakeFuncionarioRepository();
    final dependencies = AppDependencies(
      environment: const AppEnvironment(databaseType: AppDatabaseType.sqlite),
      databaseConfig: const DatabaseConfig(type: AppDatabaseType.sqlite),
      postgresConnectionTester: createPostgresConnectionTester(),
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
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SessaoViewModel(dependencies.authRepository),
          ),
        ],
        child: MaterialApp(home: LoginPage(dependencies: dependencies)),
      ),
    );

    expect(find.text('Entrar'), findsOneWidget);

    // Usuario/senha errados nao avancam.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Usuario'),
      'invalido',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Senha'),
      'admin123',
    );
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Usuario ou senha invalidos'), findsOneWidget);

    // Credenciais do seed (admin/admin123) entram no painel (Inicio).
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Usuario'),
      'admin',
    );
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });
}
