import 'dart:async';

import 'package:postgres/postgres.dart';

import '../../core/utils/postgres_connection_string.dart';
import 'postgres_connection_tester.dart';

/// Teste real de conexao (somente plataformas com socket TCP —
/// Android/desktop; na web o navegador nao abre TCP, ver factory web).
class PostgresConnectionTesterImpl implements PostgresConnectionTester {
  @override
  Future<String> testar(String connectionString) async {
    final connStr = connectionString.trim();
    final uri = Uri.tryParse(connStr);
    if (uri == null ||
        !(uri.scheme == 'postgresql' || uri.scheme == 'postgres') ||
        uri.host.isEmpty ||
        uri.pathSegments.isEmpty) {
      throw ConexaoException(
        'Connection string invalida. Use o formato: '
        'postgresql://usuario:senha@host:5432/banco',
      );
    }

    Connection? conn;
    try {
      conn = await Connection.openFromUrl(
        PostgresConnectionString.normalizar(connStr),
      ).timeout(const Duration(seconds: 15));
      final resultado = await conn.execute(
        "SELECT current_database() AS db, version() AS versao",
      );
      final linha = resultado.first.toColumnMap();
      final banco = linha['db'] as String? ?? 'desconhecido';
      final versao = (linha['versao'] as String? ?? '')
          .split(' ')
          .take(2)
          .join(' ');
      return 'Conectado ao banco "$banco" ($versao).';
    } on TimeoutException {
      throw ConexaoException(
        'Tempo esgotado ao conectar. Confira host, porta, rede e '
        'se o PostgreSQL aceita conexoes remotas (pg_hba.conf).',
      );
    } on ArgumentError catch (e) {
      throw ConexaoException('Connection string invalida: ${e.message}');
    } on PgException catch (e) {
      throw ConexaoException('PostgreSQL recusou a conexao: ${e.message}');
    } catch (e) {
      throw ConexaoException(
        'Nao foi possivel conectar: $e. Confira host, porta, usuario, '
        'senha e acesso de rede ao servidor.',
      );
    } finally {
      await conn?.close();
    }
  }
}
