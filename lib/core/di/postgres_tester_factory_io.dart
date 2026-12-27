import '../../data/services/postgres_connection_tester.dart';
import '../../data/services/postgres_connection_tester_impl.dart';

PostgresConnectionTester createPostgresConnectionTester() =>
    PostgresConnectionTesterImpl();
