import '../../data/services/postgres_connection_tester.dart';
import 'postgres_tester_factory_stub.dart'
    if (dart.library.io) 'postgres_tester_factory_io.dart'
    if (dart.library.js_interop) 'postgres_tester_factory_web.dart'
    as platform;

/// Cria o testador de conexao conforme a plataforma
/// (IO = teste real; web = nao suportado, navegador nao abre TCP).
PostgresConnectionTester createPostgresConnectionTester() =>
    platform.createPostgresConnectionTester();
