/// Especie catalogada no canil/clinica.
enum EspecieAnimal {
  cachorro('Cachorro'),
  gato('Gato'),
  coelho('Coelho');

  const EspecieAnimal(this.label);
  final String label;
}

/// Uma raca do catalogo, com imagem e caracteristicas.
/// Conteudo estatico (dados em data/catalogo), nao vem do banco:
/// e material de consulta sobre especies/racas e o canil parceiro.
class RacaAnimal {
  const RacaAnimal({
    required this.id,
    required this.nome,
    required this.especie,
    required this.imagem,
    required this.porte,
    this.pesoMinKg,
    this.pesoMaxKg,
    required this.alturaMedia,
    required this.expectativaVida,
    required this.origem,
    required this.temperamento,
    required this.nivelEnergia,
    required this.descricao,
    required this.cuidados,
    required this.canilNome,
    required this.canilCidade,
  });

  /// Identificador estavel (slug), ex.: `labrador`.
  final String id;
  final String nome;
  final EspecieAnimal especie;

  /// Caminho do asset da foto (assets/racas e nome do arquivo).
  final String imagem;

  final String porte;
  final double? pesoMinKg;
  final double? pesoMaxKg;
  final String alturaMedia;
  final String expectativaVida;
  final String origem;
  final String temperamento;
  final String nivelEnergia;
  final String descricao;
  final String cuidados;

  /// Canil parceiro da raca no catalogo.
  final String canilNome;
  final String canilCidade;

  String get faixaPeso {
    if (pesoMinKg != null && pesoMaxKg != null) {
      return '${_fmt(pesoMinKg!)} a ${_fmt(pesoMaxKg!)} kg';
    }
    if (pesoMinKg != null) return 'ate ${_fmt(pesoMinKg!)} kg';
    if (pesoMaxKg != null) return 'ate ${_fmt(pesoMaxKg!)} kg';
    return 'Variavel';
  }

  static String _fmt(double value) {
    final texto = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    return texto.replaceAll('.', ',');
  }
}
