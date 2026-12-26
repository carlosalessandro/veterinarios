import '../../data/database/postgres_app_database.dart';
import '../../data/database/sqlite_app_database.dart';
import '../config/app_environment.dart';
import '../database/app_database.dart';

/// IO (Android/desktop): SQLite em dev, PostgreSQL em producao.
AppDatabase createAppDatabase(AppEnvironment environment) =>
    environment.usePostgres
    ? PostgresAppDatabase(environment)
    : SqliteAppDatabase();
