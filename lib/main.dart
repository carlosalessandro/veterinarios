import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_environment.dart';
import 'core/di/app_dependencies.dart';

/// Ponto de entrada: le o ambiente (dev/producao), monta as dependencias
/// (SQLite local ou PostgreSQL remoto) e abre o banco.
///
/// Dev:        flutter run
/// Producao:   flutter run --dart-define=USE_POSTGRES=true \
///               --dart-define=PGHOST=... --dart-define=PGDATABASE=veterinario \
///               --dart-define=PGUSER=... --dart-define=PGPASSWORD=...
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final environment = AppEnvironment.fromEnvironment();
  final dependencies = AppDependencies.create(environment);

  try {
    await dependencies.database.initialize();
    runApp(VeterinarioApp(dependencies: dependencies));
  } catch (e) {
    debugPrint('Falha ao inicializar o banco: $e');
    runApp(DatabaseErrorApp(message: '$e'));
  }
}
