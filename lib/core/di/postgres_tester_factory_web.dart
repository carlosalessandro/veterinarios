import '../../data/services/postgres_connection_tester.dart';

class _WebUnsupportedTester implements PostgresConnectionTester {
  @override
  Future<String> testar(String connectionString) async {
    throw ConexaoException(
      'Na web (navegador) nao e possivel abrir conexao TCP direta ao '
      'PostgreSQL. Salve a configuracao e teste rodando no celular '
      'ou desktop, ou use um backend.',
    );
  }
}

PostgresConnectionTester createPostgresConnectionTester() =>
    _WebUnsupportedTester();
