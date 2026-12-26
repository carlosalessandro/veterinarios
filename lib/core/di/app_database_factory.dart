import '../config/app_environment.dart';
import '../database/app_database.dart';
import 'app_database_factory_stub.dart'
    if (dart.library.io) 'app_database_factory_io.dart'
    if (dart.library.js_interop) 'app_database_factory_web.dart'
    as platform;

/// Cria o banco conforme a plataforma:
/// - Android/desktop (dart:io): SQLite em dev, PostgreSQL em producao;
/// - Web (Edge/Chrome): banco em memoria (navegador nao tem dart:io,
///   arquivo local nem socket TCP para o PostgreSQL direto).
AppDatabase createAppDatabase(AppEnvironment environment) =>
    platform.createAppDatabase(environment);
