import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'presentation/viewmodels/sessao_viewmodel.dart';
import 'presentation/views/login/login_page.dart';

/// Raiz do app: tema, provedor da sessao e tela inicial (login).
/// As demais ViewModels sao criadas dentro de cada tela.
class VeterinarioApp extends StatelessWidget {
  const VeterinarioApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SessaoViewModel(dependencies.authRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Veterinario',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: LoginPage(dependencies: dependencies),
      ),
    );
  }
}

/// Tela exibida se o banco nao puder ser aberto na inicializacao
/// (ex.: PostgreSQL inalcancavel em producao).
class DatabaseErrorApp extends StatelessWidget {
  const DatabaseErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Veterinario',
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Nao foi possivel conectar ao banco de dados.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
