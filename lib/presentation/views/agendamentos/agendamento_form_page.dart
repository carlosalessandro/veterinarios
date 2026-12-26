import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/agendamento.dart';
import '../../viewmodels/agendamento_viewmodel.dart';
import '../widgets/app_text_field.dart';

/// Agendamento de visita: cliente, funcionario, servico, pet, data/hora.
class AgendamentoFormPage extends StatefulWidget {
  const AgendamentoFormPage({
    super.key,
    required this.viewModel,
    this.agendamento,
  });

  final AgendamentoViewModel viewModel;
  final Agendamento? agendamento;

  @override
  State<AgendamentoFormPage> createState() => _AgendamentoFormPageState();
}

class _AgendamentoFormPageState extends State<AgendamentoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _pet;
  late final TextEditingController _observacoes;
  int? _clienteId;
  int? _funcionarioId;
  late String _servico;
  late AgendamentoStatus _status;
  late DateTime _dataHora;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.agendamento;
    _pet = TextEditingController(text: a?.pet ?? '');
    _observacoes = TextEditingController(text: a?.observacoes ?? '');
    _clienteId = a?.clienteId;
    _funcionarioId = a?.funcionarioId;
    _servico = a?.servico ?? Agendamento.servicos.first;
    if (!Agendamento.servicos.contains(_servico)) {
      _servico = Agendamento.servicos.first;
    }
    _status = a?.status ?? AgendamentoStatus.agendado;
    // Padrao para novo agendamento: amanha as 10h.
    final now = DateTime.now();
    _dataHora = a?.dataHora ?? DateTime(now.year, now.month, now.day + 1, 10);
  }

  @override
  void dispose() {
    _pet.dispose();
    _observacoes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataHora,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _dataHora = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _dataHora.hour,
        _dataHora.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dataHora),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _dataHora = DateTime(
        _dataHora.year,
        _dataHora.month,
        _dataHora.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final agendamento = Agendamento(
      id: widget.agendamento?.id,
      clienteId: _clienteId!,
      funcionarioId: _funcionarioId!,
      pet: _pet.text,
      servico: _servico,
      dataHora: _dataHora,
      status: _status,
      observacoes: _observacoes.text,
    );
    final ok = await widget.viewModel.save(agendamento);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final isEditing = widget.agendamento != null;
    // So funcionarios ativos podem receber visitas.
    final funcionariosAtivos = vm.funcionarios.where((f) => f.ativo).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar agendamento' : 'Agendar visita'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _clienteId,
                decoration: const InputDecoration(
                  labelText: 'Cliente',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                items: vm.clientes
                    .where((c) => c.id != null)
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.nome, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                validator: (v) => v == null ? 'Selecione um cliente' : null,
                onChanged: (value) => setState(() => _clienteId = value),
              ),
              if (vm.clientes.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Cadastre um cliente primeiro (menu Clientes).'),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _funcionarioId,
                decoration: const InputDecoration(
                  labelText: 'Funcionario',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: funcionariosAtivos
                    .where((f) => f.id != null)
                    .map(
                      (f) => DropdownMenuItem(
                        value: f.id,
                        child: Text(
                          '${f.nome} (${f.cargo})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                validator: (v) => v == null ? 'Selecione um funcionario' : null,
                onChanged: (value) => setState(() => _funcionarioId = value),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Nome do pet',
                controller: _pet,
                icon: Icons.pets_outlined,
                validator: (v) => Validators.required(v, field: 'Pet'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _servico,
                decoration: const InputDecoration(
                  labelText: 'Servico',
                  prefixIcon: Icon(Icons.medical_services_outlined),
                ),
                items: Agendamento.servicos
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (value) => setState(() => _servico = value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(Formatters.date(_dataHora)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time_outlined),
                      label: Text(Formatters.time(_dataHora)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AgendamentoStatus>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Situacao',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: AgendamentoStatus.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _status = value!),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Observacoes',
                controller: _observacoes,
                icon: Icons.notes_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Salvando...' : 'Salvar agendamento'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
