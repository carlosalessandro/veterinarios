import 'package:flutter/material.dart';

/// Foto de uma raca ajustada por completo ao espaco (contain),
/// sem corte nem distorcao: o animal inteiro aparece, com fundo
/// suave nas barras laterais quando a proporcao nao combina.
class RacaImage extends StatelessWidget {
  const RacaImage({super.key, required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) =>
            const Icon(Icons.pets, size: 56),
      ),
    );
  }
}
