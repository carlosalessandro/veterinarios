import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/agendamento.dart';
import '../../viewmodels/agendamento_viewmodel.dart';
import '../widgets/agendamento_status_chip.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import 'agendamento_form_page.dart';

/// Lista de visitas agendadas, ordenada por data/hora.
class AgendamentoPage extends StatelessWidget {
  const AgendamentoPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AgendamentoViewModel(
        dependencies.agendamentoRepository,
        dependencies.clienteRepository,
        dependencies.funcionarioRepository,
      )..load(),
      child: const _AgendamentoView(),
    );
  }
}

class _AgendamentoView extends StatelessWidget {
  const _AgendamentoView();

  Future<void> _openForm(
    BuildContext context, {
    Agendamento? agendamento,
  }) async {
    final vm = context.read<AgendamentoViewModel>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            AgendamentoFormPage(viewModel: vm, agendamento: agendamento),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Agendamento agendamento) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Excluir agendamento',
      message:
          'Excluir a visita de ${agendamento.pet} (${agendamento.servico})?',
    );
    if (!context.mounted || !confirmed) return;
    await context.read<AgendamentoViewModel>().delete(agendamento.id!);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AgendamentoViewModel>();

    return Scaffold(
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (vm.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      vm.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                Expanded(
                  child: vm.agendamentos.isEmpty
                      ? const EmptyState(
                          icon: Icons.calendar_month_outlined,
                          message:
                              'Nenhuma visita agendada.\nToque em + para agendar.',
                        )
                      : RefreshIndicator(
                          onRefresh: vm.load,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(top: 8),
                            itemCount: vm.agendamentos.length,
                            itemBuilder: (context, index) {
                              final a = vm.agendamentos[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.pets_outlined,
                                    size: 32,
                                  ),
                                  title: Text('${a.pet} - ${a.servico}'),
                                  subtitle: Text(
                                    '${Formatters.dateTime(a.dataHora)}\n'
                                    'Cliente: ${vm.clienteNome(a.clienteId)} • '
                                    'Funcionario: ${vm.funcionarioNome(a.funcionarioId)}'
                                    '${a.observacoes.isEmpty ? '' : '\n${a.observacoes}'}',
                                  ),
                                  isThreeLine: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AgendamentoStatusChip(status: a.status),
                                      PopupMenuButton<AgendamentoStatus>(
                                        tooltip: 'Alterar situacao',
                                        onSelected: (status) =>
                                            vm.updateStatus(a.id!, status),
                                        itemBuilder: (_) => [
                                          for (final s
                                              in AgendamentoStatus.values)
                                            PopupMenuItem(
                                              value: s,
                                              child: Text(
                                                'Marcar como ${s.label.toLowerCase()}',
                                              ),
                                            ),
                                        ],
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () =>
                                            _openForm(context, agendamento: a),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => _delete(context, a),
                                      ),
                                    ],
                                  ),
                                  onTap: () =>
                                      _openForm(context, agendamento: a),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-agendamentos',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
