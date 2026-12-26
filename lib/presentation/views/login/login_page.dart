import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../core/utils/validators.dart';
import '../../viewmodels/sessao_viewmodel.dart';
import '../home/home_page.dart';
import '../widgets/app_text_field.dart';

/// Tela de login: valida o formulario e chama a SessaoViewModel.
/// Em caso de sucesso, substitui a rota pela tela inicial (com menu lateral).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _senhaController = TextEditingController();

  @override
  void dispose() {
    _usuarioController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final sessao = context.read<SessaoViewModel>();
    final loggedIn = await sessao.login(
      _usuarioController.text,
      _senhaController.text,
    );
    if (!mounted || !loggedIn) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomePage(dependencies: widget.dependencies),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessaoViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.pets, size: 72, color: scheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    'Veterinario',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Acesse com seu usuario de funcionario',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  AppTextField(
                    label: 'Usuario',
                    controller: _usuarioController,
                    icon: Icons.person_outline,
                    validator: Validators.login,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Senha',
                    controller: _senhaController,
                    icon: Icons.lock_outline,
                    obscureText: sessao.obscurePassword,
                    validator: Validators.password,
                    suffixIcon: IconButton(
                      icon: Icon(
                        sessao.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: sessao.togglePasswordVisibility,
                    ),
                  ),
                  if (sessao.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      sessao.errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: sessao.isLoading ? null : _submit,
                    child: sessao.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Entrar'),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Acesso inicial: admin / admin123',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
