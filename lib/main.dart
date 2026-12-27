import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_environment.dart';
import 'core/di/app_dependencies.dart';
import 'data/services/database_config_store.dart';

/// Ponto de entrada: le o ambiente + a configuracao salva na tela
/// Configuracoes (SQLite/PostgreSQL), monta as dependencias e abre
/// o banco. A tela Configuracoes pode reiniciar o app (via
/// [_launch]) para aplicar outra connection string sem recompilar.
///
/// Dev (padrao):   flutter run          (SQLite local)
/// Salvo na tela:  tipo + connection string ficam no dispositivo
/// Compilacao:     --dart-define=USE_POSTGRES=true --dart-define=PGHOST=...
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _launch();
}

Future<void> _launch() async {
  final baseEnvironment = AppEnvironment.fromEnvironment();

  // Configuracao salva na tela Configuracoes tem prioridade sobre
  // os padroes da compilacao.
  final store = DatabaseConfigStore();
  var environment = baseEnvironment;
  try {
    final salva = await store.load();
    if (salva != null) {
      environment = baseEnvironment.copyWith(
        databaseType: salva.type,
        postgresConnectionString: salva.postgresConnectionString,
      );
    }
  } catch (e) {
    debugPrint('Nao foi possivel ler a configuracao salva: $e');
  }

  final dependencies = AppDependencies.create(environment);
  dependencies.onRestartApp = () async {
    try {
      await dependencies.database.close();
    } catch (_) {
      // Fechamento e best-effort antes de reiniciar.
    }
    await _launch();
  };

  try {
    await dependencies.database.initialize();
    runApp(VeterinarioApp(dependencies: dependencies));
  } catch (e) {
    debugPrint('Falha ao inicializar o banco: $e');
    runApp(DatabaseErrorApp(message: '$e'));
  }
}
