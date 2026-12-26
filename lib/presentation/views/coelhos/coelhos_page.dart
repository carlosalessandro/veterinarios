import 'package:flutter/material.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../domain/entities/raca_animal.dart';
import '../catalogo/catalogo_page.dart';

/// Catalogo de RACAS DE COELHOS (todas as racas domesticas com foto).
/// Reutiliza a grade/busca/detalhe do catalogo, filtrando coelhos.
class CoelhosPage extends StatelessWidget {
  const CoelhosPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return CatalogoPage(
      dependencies: dependencies,
      especie: EspecieAnimal.coelho,
      subtitulo:
          'Catalogo de racas de coelhos domesticos — com foto e caracteristicas.',
    );
  }
}
