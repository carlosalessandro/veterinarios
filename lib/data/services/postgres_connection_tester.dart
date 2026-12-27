/// Erro amigavel do teste de conexao (mensagem pronta para a tela).
class ConexaoException implements Exception {
  ConexaoException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Testa uma connection string do PostgreSQL sem trocar o banco ativo.
abstract class PostgresConnectionTester {
  /// Retorna a descricao do banco conectado (nome/versao) em sucesso.
  Future<String> testar(String connectionString);
}
