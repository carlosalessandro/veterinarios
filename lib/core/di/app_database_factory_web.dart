import 'package:flutter/foundation.dart';

import '../../data/database/in_memory_app_database.dart';
import '../config/app_environment.dart';
import '../database/app_database.dart';

/// Web: banco em memoria. O navegador nao acessa dart:io/arquivo local
/// nem abre socket TCP para o PostgreSQL — producao web exige backend API.
AppDatabase createAppDatabase(AppEnvironment environment) {
  if (environment.usePostgres) {
    debugPrint(
      'Web nao suporta conexao direta ao PostgreSQL; '
      'usando banco em memoria (dev).',
    );
  }
  return InMemoryAppDatabase();
}
