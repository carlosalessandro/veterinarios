import 'app_environment.dart';

/// Configuracao de banco escolhida na tela Configuracoes e salva
/// no dispositivo (ver DatabaseConfigStore).
class DatabaseConfig {
  const DatabaseConfig({
    required this.type,
    this.postgresConnectionString = '',
  });

  final AppDatabaseType type;

  /// Ex.: postgresql://usuario:senha@host:5432/banco?sslmode=require
  /// Vazia quando o tipo e SQLite (ou quando o PostgreSQL foi
  /// configurado pelos campos PGHOST/PGUSER/... da compilacao).
  final String postgresConnectionString;

  bool get usePostgres => type == AppDatabaseType.postgres;

  /// Descricao segura para exibicao (senha mascarada).
  String get descricaoMascarada {
    if (!usePostgres) return 'SQLite local (arquivo no dispositivo)';
    final conn = postgresConnectionString.trim();
    if (conn.isEmpty) return 'PostgreSQL (configurado na compilacao)';
    final uri = Uri.tryParse(conn);
    if (uri == null || !uri.hasAuthority) {
      return 'PostgreSQL (connection string)';
    }
    final usuario = uri.userInfo.split(':').first;
    final porta = uri.hasPort ? ':${uri.port}' : '';
    return 'PostgreSQL: $usuario:***@${uri.host}$porta${uri.path}';
  }
}
