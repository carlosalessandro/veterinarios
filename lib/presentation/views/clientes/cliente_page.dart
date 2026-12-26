import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../domain/entities/cliente.dart';
import '../../viewmodels/cliente_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import 'cliente_form_page.dart';

/// Lista/busca de clientes. O cadastro/edição fica em [ClienteFormPage].
class ClientePage extends StatelessWidget {
  const ClientePage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ClienteViewModel(dependencies.clienteRepository)..load(),
      child: const _ClienteView(),
    );
  }
}

class _ClienteView extends StatelessWidget {
  const _ClienteView();

  Future<void> _openForm(BuildContext context, {Cliente? cliente}) async {
    final vm = context.read<ClienteViewModel>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ClienteFormPage(viewModel: vm, cliente: cliente),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Cliente cliente) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Excluir cliente',
      message:
          'Excluir ${cliente.nome}? As visitas dele tambem serao removidas.',
    );
    if (!context.mounted || !confirmed) return;
    await context.read<ClienteViewModel>().delete(cliente.id!);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClienteViewModel>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: AppTextField(
              label: 'Buscar por nome ou e-mail',
              icon: Icons.search,
              onChanged: vm.search,
            ),
          ),
          if (vm.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                vm.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.clientes.isEmpty
                ? const EmptyState(
                    icon: Icons.people_alt_outlined,
                    message:
                        'Nenhum cliente cadastrado.\nToque em + para adicionar.',
                  )
                : RefreshIndicator(
                    onRefresh: vm.load,
                    child: ListView.builder(
                      itemCount: vm.clientes.length,
                      itemBuilder: (context, index) {
                        final cliente = vm.clientes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                cliente.nome.isEmpty
                                    ? '?'
                                    : cliente.nome[0].toUpperCase(),
                              ),
                            ),
                            title: Text(cliente.nome),
                            subtitle: Text(
                              '${cliente.email}\n${cliente.telefone}',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _openForm(context, cliente: cliente),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _delete(context, cliente),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-clientes',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
