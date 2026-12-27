/// Normalizacao de connection strings do PostgreSQL para o pacote
/// `postgres` (Dart), que rejeita parametros desconhecidos com
/// `ArgumentError: Unrecognized connection parameter`.
///
/// Servidores como o Neon incluem `channel_binding=require` na
/// string gerada — parametro do libpq que o pacote Dart nao aceita
/// (ele usa SCRAM-SHA-256 sem channel binding). Removemos qualquer
/// parametro fora da lista suportada, preservando usuario, senha,
/// host, porta, banco e sslmode.
abstract final class PostgresConnectionString {
  static const _suportados = {
    'application_name',
    'client_encoding',
    'connect_timeout',
    'database',
    'host',
    'keepalives',
    'keepalives_count',
    'keepalives_idle',
    'keepalives_interval',
    'password',
    'port',
    'query_timeout',
    'replication',
    'sslcert',
    'sslkey',
    'sslmode',
    'sslrootcert',
    'user',
    'username',
  };

  static String normalizar(String connectionString) {
    final aparada = connectionString.trim();
    final uri = Uri.tryParse(aparada);
    if (uri == null ||
        !(uri.scheme == 'postgresql' || uri.scheme == 'postgres')) {
      return aparada;
    }
    final mantidos = <String, String>{
      for (final entry in uri.queryParameters.entries)
        if (_suportados.contains(entry.key)) entry.key: entry.value,
    };
    return uri.replace(queryParameters: mantidos).toString();
  }
}
