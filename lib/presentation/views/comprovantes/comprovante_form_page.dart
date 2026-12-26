import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/agendamento.dart';
import '../../../domain/entities/comprovante.dart';
import '../../viewmodels/comprovante_viewmodel.dart';
import '../widgets/app_text_field.dart';

/// Geracao de comprovante/recibo para um cliente cadastrado e o
/// servico realizado (pode vir de uma visita agendada).
class ComprovanteFormPage extends StatefulWidget {
  const ComprovanteFormPage({super.key, required this.viewModel});

  final ComprovanteViewModel viewModel;

  @override
  State<ComprovanteFormPage> createState() => _ComprovanteFormPageState();
}

class _ComprovanteFormPageState extends State<ComprovanteFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _servicoController = TextEditingController();
  final _petController = TextEditingController();
  final _valorController = TextEditingController();
  final _observacoesController = TextEditingController();

  int? _clienteId;
  int? _agendamentoId;
  int? _funcionarioId;
  FormaPagamento _formaPagamento = FormaPagamento.pix;
  DateTime _dataPagamento = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _servicoController.dispose();
    _petController.dispose();
    _valorController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  /// Aceita "150", "150,00" e "1.500,00".
  double? _parseValor(String text) {
    var value = text.trim().replaceAll('R\$', '').trim();
    if (value.contains(',') && value.contains('.')) {
      value = value.replaceAll('.', '');
    }
    return double.tryParse(value.replaceAll(',', '.'));
  }

  void _onClienteChanged(int? clienteId) {
    setState(() {
      _clienteId = clienteId;
      _agendamentoId = null;
    });
  }

  void _onAgendamentoChanged(int? agendamentoId) {
    setState(() => _agendamentoId = agendamentoId);
    if (agendamentoId == null) return;
    final visita = widget.viewModel.agendamentos
        .where((a) => a.id == agendamentoId)
        .firstOrNull;
    if (visita == null) return;
    // Puxa servico/pet/funcionario da visita realizada.
    setState(() {
      _servicoController.text = visita.servico;
      _petController.text = visita.pet;
      _funcionarioId = visita.funcionarioId;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataPagamento,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _dataPagamento = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _dataPagamento.hour,
        _dataPagamento.minute,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final valor = _parseValor(_valorController.text);
    if (valor == null || valor <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Informe um valor valido')));
      return;
    }
    setState(() => _saving = true);
    final comprovante = Comprovante(
      clienteId: _clienteId!,
      funcionarioId: _funcionarioId,
      agendamentoId: _agendamentoId,
      pet: _petController.text,
      servico: _servicoController.text,
      valor: valor,
      formaPagamento: _formaPagamento,
      dataPagamento: _dataPagamento,
      observacoes: _observacoesController.text,
    );
    final ok = await widget.viewModel.save(comprovante);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Gerar comprovante')),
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
                onChanged: _onClienteChanged,
              ),
              if (vm.clientes.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Cadastre um cliente primeiro (menu Clientes).'),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _agendamentoId,
                decoration: const InputDecoration(
                  labelText: 'Visita servico realizado (opcional)',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
                items: vm
                    .agendamentosDoCliente(_clienteId)
                    .map(
                      (Agendamento a) => DropdownMenuItem<int>(
                        value: a.id,
                        child: Text(
                          '${a.pet} - ${a.servico} (${Formatters.date(a.dataHora)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _clienteId == null ? null : _onAgendamentoChanged,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Servico realizado',
                controller: _servicoController,
                icon: Icons.medical_services_outlined,
                validator: (v) => Validators.required(v, field: 'Servico'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Nome do pet',
                controller: _petController,
                icon: Icons.pets_outlined,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _funcionarioId,
                decoration: const InputDecoration(
                  labelText: 'Funcionario / atendente',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: vm.funcionarios
                    .where((f) => f.ativo && f.id != null)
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
                onChanged: (value) => setState(() => _funcionarioId = value),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Valor pago (R\$)',
                controller: _valorController,
                icon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  final erro = Validators.required(v, field: 'Valor');
                  if (erro != null) return erro;
                  final valor = _parseValor(v!);
                  return (valor == null || valor <= 0)
                      ? 'Valor invalido'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<FormaPagamento>(
                initialValue: _formaPagamento,
                decoration: const InputDecoration(
                  labelText: 'Forma de pagamento',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                items: FormaPagamento.values
                    .map(
                      (f) => DropdownMenuItem(value: f, child: Text(f.label)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _formaPagamento = value!),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  'Data do pagamento: ${Formatters.dateTime(_dataPagamento)}',
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Observacoes',
                controller: _observacoesController,
                icon: Icons.notes_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Gerando...' : 'Gerar comprovante'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
