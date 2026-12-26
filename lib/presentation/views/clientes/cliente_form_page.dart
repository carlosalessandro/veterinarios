import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';
import '../../../domain/entities/cliente.dart';
import '../../viewmodels/cliente_viewmodel.dart';
import '../widgets/app_text_field.dart';

/// Cadastro/edição de cliente. Salva via [ClienteViewModel] e volta.
class ClienteFormPage extends StatefulWidget {
  const ClienteFormPage({super.key, required this.viewModel, this.cliente});

  final ClienteViewModel viewModel;
  final Cliente? cliente;

  @override
  State<ClienteFormPage> createState() => _ClienteFormPageState();
}

class _ClienteFormPageState extends State<ClienteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _telefone;
  late final TextEditingController _email;
  late final TextEditingController _cpf;
  late final TextEditingController _endereco;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.cliente;
    _nome = TextEditingController(text: c?.nome ?? '');
    _telefone = TextEditingController(text: c?.telefone ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _cpf = TextEditingController(text: c?.cpf ?? '');
    _endereco = TextEditingController(text: c?.endereco ?? '');
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _cpf.dispose();
    _endereco.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final cliente = Cliente(
      id: widget.cliente?.id,
      nome: _nome.text,
      telefone: _telefone.text,
      email: _email.text,
      cpf: _cpf.text,
      endereco: _endereco.text,
    );
    final ok = await widget.viewModel.save(cliente);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.cliente != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar cliente' : 'Novo cliente'),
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
              AppTextField(
                label: 'Telefone',
                controller: _telefone,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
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
                label: 'CPF (opcional)',
                controller: _cpf,
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Endereco',
                controller: _endereco,
                icon: Icons.location_on_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Salvando...' : 'Salvar cliente'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
