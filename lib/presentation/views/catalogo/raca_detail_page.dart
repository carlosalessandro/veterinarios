import 'package:flutter/material.dart';

import '../../../domain/entities/raca_animal.dart';
import 'widgets/raca_image.dart';

/// Detalhe de uma raca: foto grande, caracteristicas, cuidados e canil.
class RacaDetailPage extends StatelessWidget {
  const RacaDetailPage({super.key, required this.raca});

  final RacaAnimal raca;

  Widget _caracteristica(
    BuildContext context,
    IconData icon,
    String rotulo,
    String valor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 128,
            child: Text(
              rotulo,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(raca.nome)),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: RacaImage(assetPath: raca.imagem),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        raca.nome,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.pets, size: 16),
                      label: Text(raca.especie.label),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(raca.descricao),
                const SizedBox(height: 16),
                Text(
                  'Caracteristicas',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                _caracteristica(context, Icons.straighten, 'Porte', raca.porte),
                _caracteristica(
                  context,
                  Icons.monitor_weight_outlined,
                  'Peso (adulto)',
                  raca.faixaPeso,
                ),
                _caracteristica(
                  context,
                  Icons.height_outlined,
                  raca.especie == EspecieAnimal.coelho
                      ? 'Comprimento / orelhas'
                      : 'Altura media',
                  raca.alturaMedia,
                ),
                _caracteristica(
                  context,
                  Icons.favorite_border,
                  'Expectativa de vida',
                  raca.expectativaVida,
                ),
                _caracteristica(
                  context,
                  Icons.public_outlined,
                  'Origem',
                  raca.origem,
                ),
                _caracteristica(
                  context,
                  Icons.favorite,
                  'Temperamento',
                  raca.temperamento,
                ),
                _caracteristica(
                  context,
                  Icons.bolt_outlined,
                  'Nivel de energia',
                  raca.nivelEnergia,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.health_and_safety_outlined),
                            const SizedBox(width: 8),
                            Text(
                              'Cuidados',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(raca.cuidados),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.home_work_outlined),
                            const SizedBox(width: 8),
                            Text(
                              'Canil parceiro',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          raca.canilNome,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(raca.canilCidade),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
