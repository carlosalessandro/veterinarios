import '../../data/services/postgres_connection_tester.dart';
import 'postgres_tester_factory_web.dart' as web;

/// Fallback: mesmo comportamento da web (sem TCP direto).
PostgresConnectionTester createPostgresConnectionTester() =>
    web.createPostgresConnectionTester();
