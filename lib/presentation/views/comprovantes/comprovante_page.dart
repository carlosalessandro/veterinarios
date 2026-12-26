import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/comprovante.dart';
import '../../viewmodels/comprovante_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import 'comprovante_detail_page.dart';
import 'comprovante_form_page.dart';

/// Lista de comprovantes/recibos por cliente e servico realizado.
/// Ao tocar, abre o recibo (visualizacao estilo cupom) com exportacao PDF.
class ComprovantePage extends StatelessWidget {
  const ComprovantePage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ComprovanteViewModel(
        dependencies.comprovanteRepository,
        dependencies.clienteRepository,
        dependencies.funcionarioRepository,
        dependencies.agendamentoRepository,
      )..load(),
      child: const _ComprovanteView(),
    );
  }
}

class _ComprovanteView extends StatelessWidget {
  const _ComprovanteView();

  Future<void> _openDetail(
    BuildContext context,
    Comprovante comprovante,
  ) async {
    final vm = context.read<ComprovanteViewModel>();
    final cliente = vm.clientes
        .where((c) => c.id == comprovante.clienteId)
        .firstOrNull;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ComprovanteDetailPage(
          comprovante: comprovante,
          clienteNome: vm.clienteNome(comprovante.clienteId),
          clienteCpf: cliente?.cpf ?? '',
          clienteTelefone: cliente?.telefone ?? '',
          funcionarioNome: vm.funcionarioNome(comprovante.funcionarioId),
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context) async {
    final vm = context.read<ComprovanteViewModel>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ComprovanteFormPage(viewModel: vm)),
    );
  }

  Future<void> _delete(BuildContext context, Comprovante comprovante) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Excluir comprovante',
      message:
          'Excluir o recibo de ${comprovante.servico} '
          '(${Formatters.money(comprovante.valor)})?',
    );
    if (!context.mounted || !confirmed) return;
    await context.read<ComprovanteViewModel>().delete(comprovante.id!);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ComprovanteViewModel>();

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
                  child: vm.comprovantes.isEmpty
                      ? const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          message:
                              'Nenhum comprovante gerado.\nToque em + para gerar um recibo.',
                        )
                      : RefreshIndicator(
                          onRefresh: vm.load,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(top: 8),
                            itemCount: vm.comprovantes.length,
                            itemBuilder: (context, index) {
                              final c = vm.comprovantes[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 32,
                                  ),
                                  title: Text(c.servico),
                                  subtitle: Text(
                                    'Cliente: ${vm.clienteNome(c.clienteId)}\n'
                                    '${Formatters.dateTime(c.dataPagamento)} • '
                                    '${c.formaPagamento.label}',
                                  ),
                                  isThreeLine: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        Formatters.money(c.valor),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline),
                                        tooltip: 'Excluir',
                                        onPressed: () => _delete(context, c),
                                      ),
                                    ],
                                  ),
                                  onTap: () => _openDetail(context, c),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-comprovantes',
        onPressed: () => _openForm(context),
        tooltip: 'Gerar comprovante',
        child: const Icon(Icons.add),
      ),
    );
  }
}
