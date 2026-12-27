/// Tipo de banco usado pelo app.
enum AppDatabaseType { sqlite, postgres }

/// Configuracao de ambiente (dev x producao).
///
/// Dev (padrao): SQLite local no dispositivo.
/// Producao: PostgreSQL remoto, ligado com --dart-define:
///
///   flutter run --dart-define=USE_POSTGRES=true \
///     --dart-define=PGHOST=meu-servidor \
///     --dart-define=PGDATABASE=veterinario \
///     --dart-define=PGUSER=vet_app \
///     --dart-define=PGPASSWORD=segredo
class AppEnvironment {
  const AppEnvironment({
    required this.databaseType,
    this.postgresHost = 'localhost',
    this.postgresPort = 5432,
    this.postgresDatabase = 'veterinario',
    this.postgresUser = 'postgres',
    this.postgresPassword = '',
    this.postgresConnectionString = '',
    this.ollamaBaseUrl = 'http://localhost:11434',
    this.ollamaModel = 'llama3.2-vision',
  });

  final AppDatabaseType databaseType;
  final String postgresHost;
  final int postgresPort;
  final String postgresDatabase;
  final String postgresUser;
  final String postgresPassword;

  /// Connection string completa (tem prioridade sobre os campos
  /// PGHOST/PGUSER/... quando preenchida — vem da tela Configuracoes
  /// ou da --dart-define=PGCONNECTION_STRING).
  final String postgresConnectionString;

  AppEnvironment copyWith({
    AppDatabaseType? databaseType,
    String? postgresConnectionString,
  }) => AppEnvironment(
    databaseType: databaseType ?? this.databaseType,
    postgresHost: postgresHost,
    postgresPort: postgresPort,
    postgresDatabase: postgresDatabase,
    postgresUser: postgresUser,
    postgresPassword: postgresPassword,
    postgresConnectionString:
        postgresConnectionString ?? this.postgresConnectionString,
    ollamaBaseUrl: ollamaBaseUrl,
    ollamaModel: ollamaModel,
  );

  /// IA local (Ollama) da tela de identificacao. Offline: o servidor
  /// roda na propria maquina/rede (padrao localhost:11434; no emulador
  /// Android usar http://10.0.2.2:11434 e no celular fisico o IP do PC).
  final String ollamaBaseUrl;
  final String ollamaModel;

  bool get usePostgres => databaseType == AppDatabaseType.postgres;

  /// Le a configuracao das --dart-define passadas na compilacao.
  factory AppEnvironment.fromEnvironment() {
    const usePostgres = bool.fromEnvironment('USE_POSTGRES');
    return AppEnvironment(
      databaseType: usePostgres
          ? AppDatabaseType.postgres
          : AppDatabaseType.sqlite,
      postgresHost: const String.fromEnvironment(
        'PGHOST',
        defaultValue: 'localhost',
      ),
      postgresPort: const int.fromEnvironment('PGPORT', defaultValue: 5432),
      postgresDatabase: const String.fromEnvironment(
        'PGDATABASE',
        defaultValue: 'veterinario',
      ),
      postgresUser: const String.fromEnvironment(
        'PGUSER',
        defaultValue: 'postgres',
      ),
      postgresPassword: const String.fromEnvironment('PGPASSWORD'),
      postgresConnectionString: const String.fromEnvironment(
        'PGCONNECTION_STRING',
      ),
      ollamaBaseUrl: const String.fromEnvironment(
        'OLLAMA_URL',
        defaultValue: 'http://localhost:11434',
      ),
      ollamaModel: const String.fromEnvironment(
        'OLLAMA_MODEL',
        defaultValue: 'llama3.2-vision',
      ),
    );
  }
}
