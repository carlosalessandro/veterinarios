/// Previsao (estimativa) de um cruzamento entre duas racas,
/// calculada pelo CruzamentoService a partir das caracteristicas
/// dos pais. Nao e deterministica: filhotes reais variam por genetica.
class PrevisaoCruzamento {
  const PrevisaoCruzamento({
    required this.nomeSugerido,
    required this.ehRacaPura,
    required this.portePrevisto,
    this.pesoMinKg,
    this.pesoMaxKg,
    required this.alturaMediaTexto,
    required this.expectativaVidaTexto,
    required this.nivelEnergiaPrevisto,
    required this.tracosComuns,
    required this.temperamentoPai,
    required this.temperamentoMae,
    required this.avisos,
    this.personalidade = const [],
    this.porteProbabilidades = const {},
    this.pelagemProbabilidades = const {},
    this.coresProvaveis = const {},
    this.pesoP10Kg,
    this.pesoP90Kg,
    this.expectativaVidaMediaAnos,
    this.riscosSaude = const [],
    this.chanceHipoalergenico = 'Desconhecida',
  });

  /// Ex.: "Labradoodle", ou "Labrador Retriever x Poodle".
  final String nomeSugerido;
  final bool ehRacaPura;
  final String portePrevisto;
  final double? pesoMinKg;
  final double? pesoMaxKg;
  final String alturaMediaTexto;
  final String expectativaVidaTexto;
  final String nivelEnergiaPrevisto;
  final List<String> tracosComuns;
  final String temperamentoPai;
  final String temperamentoMae;
  final List<String> avisos;

  /// Traços de personalidade previstos (pai, mae, filhote esperado).
  final List<TracoPrevisao> personalidade;

  /// Probabilidade (0..1) de cada porte: Miniatura...Gigante.
  final Map<String, double> porteProbabilidades;

  /// Probabilidade (0..1) de pelagem Curta/Media/Longa.
  final Map<String, double> pelagemProbabilidades;

  /// Cor predominante provavel -> probabilidade (0..1).
  final Map<String, double> coresProvaveis;

  /// Faixa provavel de peso (10o-90o percentil estimado).
  final double? pesoP10Kg;
  final double? pesoP90Kg;

  /// Media ponderada da expectativa de vida, em anos.
  final double? expectativaVidaMediaAnos;

  /// Riscos de saude combinados dos dois pais.
  final List<RiscoPrevisao> riscosSaude;

  /// Alta / Moderada / Baixa / Desconhecida.
  final String chanceHipoalergenico;

  String? get porteMaisProvavel {
    if (porteProbabilidades.isEmpty) return null;
    return porteProbabilidades.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  String? get pelagemMaisProvavel {
    if (pelagemProbabilidades.isEmpty) return null;
    return pelagemProbabilidades.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  String get faixaPesoProvavel {
    if (pesoP10Kg != null && pesoP90Kg != null) {
      return '${_fmt(pesoP10Kg!)} a ${_fmt(pesoP90Kg!)} kg';
    }
    return faixaPeso;
  }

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

/// Um traço de personalidade previsto para o filhote.
class TracoPrevisao {
  const TracoPrevisao({
    required this.nome,
    this.pai,
    this.mae,
    required this.filhoEsperado,
    required this.faixaMin,
    required this.faixaMax,
  });

  final String nome;

  /// Escores 0-100 de cada pai (null = sem dados).
  final int? pai;
  final int? mae;

  /// Valor central esperado para o filhote (0-100).
  final double filhoEsperado;

  /// Faixa provavel do filhote (0-100).
  final int faixaMin;
  final int faixaMax;
}

/// Um risco de saude combinado, com nivel estimado.
class RiscoPrevisao {
  const RiscoPrevisao({required this.condicao, required this.nivel});

  final String condicao;

  /// Alto (esta nos dois pais) ou Moderado (esta em um dos pais).
  final String nivel;
}
