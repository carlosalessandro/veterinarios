import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_environment.dart';
import '../../core/config/database_config.dart';

/// Persiste a configuracao de banco escolhida na tela Configuracoes
/// (tipo + connection string) no dispositivo, para valer nas
/// proximas aberturas do app.
class DatabaseConfigStore {
  DatabaseConfigStore([Future<SharedPreferences> Function()? loader])
    : _loader = loader ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _loader;

  static const _keyTipo = 'db_tipo';
  static const _keyConnectionString = 'db_pg_connection_string';

  Future<DatabaseConfig?> load() async {
    final prefs = await _loader();
    final tipoSalvo = prefs.getString(_keyTipo);
    if (tipoSalvo == null) return null;
    return DatabaseConfig(
      type: tipoSalvo == AppDatabaseType.postgres.name
          ? AppDatabaseType.postgres
          : AppDatabaseType.sqlite,
      postgresConnectionString: prefs.getString(_keyConnectionString) ?? '',
    );
  }

  Future<void> save(DatabaseConfig config) async {
    final prefs = await _loader();
    await prefs.setString(_keyTipo, config.type.name);
    await prefs.setString(
      _keyConnectionString,
      config.type == AppDatabaseType.postgres
          ? config.postgresConnectionString
          : '',
    );
  }

  Future<void> clear() async {
    final prefs = await _loader();
    await prefs.remove(_keyTipo);
    await prefs.remove(_keyConnectionString);
  }
}
