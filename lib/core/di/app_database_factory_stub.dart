import '../../data/database/in_memory_app_database.dart';
import '../config/app_environment.dart';
import '../database/app_database.dart';

/// Fallback para plataformas sem dart:io nem js_interop.
AppDatabase createAppDatabase(AppEnvironment environment) =>
    InMemoryAppDatabase();
