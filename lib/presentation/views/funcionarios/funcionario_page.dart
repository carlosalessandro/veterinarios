import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../domain/entities/funcionario.dart';
import '../../viewmodels/funcionario_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import 'funcionario_form_page.dart';

/// Lista/busca de funcionarios. O cadastro/edição fica em [FuncionarioFormPage].
class FuncionarioPage extends StatelessWidget {
  const FuncionarioPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          FuncionarioViewModel(dependencies.funcionarioRepository)..load(),
      child: const _FuncionarioView(),
    );
  }
}

class _FuncionarioView extends StatelessWidget {
  const _FuncionarioView();

  Future<void> _openForm(
    BuildContext context, {
    Funcionario? funcionario,
  }) async {
    final vm = context.read<FuncionarioViewModel>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            FuncionarioFormPage(viewModel: vm, funcionario: funcionario),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Funcionario funcionario) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Excluir funcionario',
      message: 'Excluir ${funcionario.nome}?',
    );
    if (!context.mounted || !confirmed) return;
    await context.read<FuncionarioViewModel>().delete(funcionario.id!);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FuncionarioViewModel>();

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
                : vm.funcionarios.isEmpty
                ? const EmptyState(
                    icon: Icons.badge_outlined,
                    message:
                        'Nenhum funcionario cadastrado.\nToque em + para adicionar.',
                  )
                : RefreshIndicator(
                    onRefresh: vm.load,
                    child: ListView.builder(
                      itemCount: vm.funcionarios.length,
                      itemBuilder: (context, index) {
                        final funcionario = vm.funcionarios[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                funcionario.nome.isEmpty
                                    ? '?'
                                    : funcionario.nome[0].toUpperCase(),
                              ),
                            ),
                            title: Text(funcionario.nome),
                            subtitle: Text(
                              '${funcionario.cargo}\n${funcionario.email}',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Chip(
                                  label: Text(
                                    funcionario.ativo ? 'Ativo' : 'Inativo',
                                  ),
                                  labelStyle: TextStyle(
                                    color: funcionario.ativo
                                        ? Colors.green
                                        : Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _openForm(
                                    context,
                                    funcionario: funcionario,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      _delete(context, funcionario),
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
        heroTag: 'fab-funcionarios',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
