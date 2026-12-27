import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../domain/entities/raca_animal.dart';
import '../../viewmodels/catalogo_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/empty_state.dart';
import 'raca_detail_page.dart';
import 'widgets/raca_image.dart';

/// Catalogo UNICO de racas (foto, busca e caracteristicas), com
/// filtro por especie: Todas, Cachorros ou Coelhos.
/// (Gatos entram numa proxima fase.)
class CatalogoPage extends StatelessWidget {
  const CatalogoPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CatalogoViewModel(dependencies.racaRepository)..load(),
      child: const _CatalogoView(),
    );
  }
}

class _CatalogoView extends StatelessWidget {
  const _CatalogoView();

  void _abrirDetalhe(BuildContext context, RacaAnimal raca) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => RacaDetailPage(raca: raca)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogoViewModel>();

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: AppTextField(
              label: 'Buscar raca (ex.: Labrador)',
              icon: Icons.search,
              onChanged: vm.buscar,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(switch (vm.especie) {
                  null =>
                    'Todas as especies — cachorros e coelhos (gatos em breve).',
                  EspecieAnimal.cachorro => 'Somente cachorros.',
                  EspecieAnimal.coelho => 'Somente coelhos.',
                  EspecieAnimal.gato => 'Somente gatos.',
                }, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: vm.especie == null,
                      onSelected: (_) => vm.filtrarEspecie(null),
                    ),
                    ChoiceChip(
                      label: const Text('Cachorros'),
                      selected: vm.especie == EspecieAnimal.cachorro,
                      onSelected: (_) =>
                          vm.filtrarEspecie(EspecieAnimal.cachorro),
                    ),
                    ChoiceChip(
                      label: const Text('Coelhos'),
                      selected: vm.especie == EspecieAnimal.coelho,
                      onSelected: (_) =>
                          vm.filtrarEspecie(EspecieAnimal.coelho),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.racas.isEmpty
                ? const EmptyState(
                    icon: Icons.pets_outlined,
                    message: 'Nenhuma raca encontrada para esse filtro.',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: vm.racas.length,
                    itemBuilder: (context, index) {
                      final raca = vm.racas[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _abrirDetalhe(context, raca),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: RacaImage(assetPath: raca.imagem),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      raca.nome,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${raca.especie.label} - ${raca.porte}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      raca.faixaPeso,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.home_outlined,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            raca.canilNome,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
