/// Resultado da identificacao de um animal a partir de uma foto
/// (analise por IA local/Ollama). O peso e uma ESTIMATIVA — uma foto
/// sozinha nao mede o animal; ver o aviso na tela de identificacao.
class IdentificacaoAnimal {
  const IdentificacaoAnimal({
    this.especie = '',
    this.raca = '',
    this.pesoMinKg,
    this.pesoMaxKg,
    this.pesoMedioKg,
    this.porte = '',
    this.corPredominante = '',
    this.caracteristicas = '',
    this.confianca,
    this.observacoes = '',
  });

  final String especie;
  final String raca;
  final double? pesoMinKg;
  final double? pesoMaxKg;
  final double? pesoMedioKg;
  final String porte;
  final String corPredominante;
  final String caracteristicas;

  /// 0..1 (null quando o modelo nao informou).
  final double? confianca;
  final String observacoes;

  String get faixaPeso => (pesoMinKg != null && pesoMaxKg != null)
      ? '${_fmt(pesoMinKg!)} a ${_fmt(pesoMaxKg!)} kg'
      : (pesoMedioKg != null ? '${_fmt(pesoMedioKg!)} kg' : 'sem estimativa');

  static String _fmt(double value) =>
      value.toStringAsFixed(1).replaceAll('.', ',');

  /// Monta a partir do JSON devolvido pelo modelo de visao,
  /// tolerando variacoes de nome de campo entre modelos.
  factory IdentificacaoAnimal.fromJson(Map<String, dynamic> json) {
    final min = _num(json, ['peso_min_kg', 'peso_min', 'weight_min_kg']);
    final max = _num(json, ['peso_max_kg', 'peso_max', 'weight_max_kg']);
    final medio =
        _num(json, ['peso_medio_kg', 'peso_kg', 'peso_estimado_kg']) ??
        ((min != null && max != null) ? (min + max) / 2 : (min ?? max));
    var confianca = _num(json, ['confianca', 'confidence', 'precisao']);
    if (confianca != null && confianca > 1) confianca = confianca / 100;

    return IdentificacaoAnimal(
      especie: _str(json, ['especie', 'species']),
      raca: _str(json, ['raca', 'raca_detectada', 'breed']),
      pesoMinKg: min,
      pesoMaxKg: max,
      pesoMedioKg: medio,
      porte: _str(json, ['porte', 'size', 'tamanho']),
      corPredominante: _str(json, ['cor_predominante', 'cor', 'color']),
      caracteristicas: _str(json, [
        'caracteristicas',
        'characteristics',
        'descricao',
      ]),
      confianca: confianca?.clamp(0, 1),
      observacoes: _str(json, ['observacoes', 'observations', 'nota']),
    );
  }

  static String _str(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      if (value is List && value.isNotEmpty) {
        return value.map((e) => e.toString()).join(', ');
      }
    }
    return '';
  }

  static double? _num(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(
          value.replaceAll(RegExp(r'[^0-9,.-]'), '').replaceAll(',', '.'),
        );
        if (parsed != null) return parsed;
      }
    }
    return null;
  }
}
