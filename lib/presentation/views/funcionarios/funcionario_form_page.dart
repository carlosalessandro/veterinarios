import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';
import '../../../domain/entities/funcionario.dart';
import '../../viewmodels/funcionario_viewmodel.dart';
import '../widgets/app_text_field.dart';

/// Cadastro/edição de funcionario (inclui a senha de acesso ao app).
class FuncionarioFormPage extends StatefulWidget {
  const FuncionarioFormPage({
    super.key,
    required this.viewModel,
    this.funcionario,
  });

  final FuncionarioViewModel viewModel;
  final Funcionario? funcionario;

  @override
  State<FuncionarioFormPage> createState() => _FuncionarioFormPageState();
}

class _FuncionarioFormPageState extends State<FuncionarioFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _telefone;
  late final TextEditingController _email;
  late final TextEditingController _usuario;
  late final TextEditingController _senha;
  late String _cargo;
  late bool _ativo;
  bool _obscureSenha = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final f = widget.funcionario;
    _nome = TextEditingController(text: f?.nome ?? '');
    _telefone = TextEditingController(text: f?.telefone ?? '');
    _email = TextEditingController(text: f?.email ?? '');
    _usuario = TextEditingController(text: f?.usuario ?? '');
    _senha = TextEditingController(text: f?.senha ?? '');
    _cargo = f?.cargo ?? Funcionario.cargos.first;
    if (!Funcionario.cargos.contains(_cargo)) {
      _cargo = Funcionario.cargos.first;
    }
    _ativo = f?.ativo ?? true;
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _usuario.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final funcionario = Funcionario(
      id: widget.funcionario?.id,
      nome: _nome.text,
      cargo: _cargo,
      telefone: _telefone.text,
      email: _email.text,
      usuario: _usuario.text,
      senha: _senha.text,
      ativo: _ativo,
    );
    final ok = await widget.viewModel.save(funcionario);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.funcionario != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar funcionario' : 'Novo funcionario'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Nome completo',
                controller: _nome,
                icon: Icons.person_outline,
                validator: (v) => Validators.required(v, field: 'Nome'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _cargo,
                decoration: const InputDecoration(
                  labelText: 'Cargo',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                items: Funcionario.cargos
                    .map(
                      (cargo) =>
                          DropdownMenuItem(value: cargo, child: Text(cargo)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _cargo = value!),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Telefone',
                controller: _telefone,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Usuario (login)',
                controller: _usuario,
                icon: Icons.person_outline,
                validator: Validators.usuario,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'E-mail',
                controller: _email,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Senha (login)',
                controller: _senha,
                icon: Icons.lock_outline,
                obscureText: _obscureSenha,
                validator: Validators.password,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureSenha
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _obscureSenha = !_obscureSenha),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Funcionario ativo'),
                subtitle: const Text('Inativo nao consegue fazer login'),
                value: _ativo,
                onChanged: (value) => setState(() => _ativo = value),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Salvando...' : 'Salvar funcionario'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
