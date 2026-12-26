import 'dart:math' as math;

import '../../domain/entities/perfil_raca.dart';
import '../../domain/entities/previsao_cruzamento.dart';
import '../../domain/entities/raca_animal.dart';

/// Previsao profissional de cruzamento entre duas racas.
///
/// Modelo probabilistico sobre o perfil catalogado dos pais:
/// - personalidade: escores 0-100 do pai e da mae; o filhote esperado
///   e a media, com faixa provavel conforme a divergencia entre pais;
/// - porte e pelagem: distribuicoes de probabilidade (0..1) suavizadas
///   a partir das categorias dos pais;
/// - cores: peso 50% para cada pai, dividido entre suas cores;
/// - peso adulto: media ponderada com faixa provavel P10-P90;
/// - saude: riscos presentes nos dois pais = Alto; em um = Moderado.
///
/// E uma estimativa de padrao racial, nao um teste genetico.
abstract final class CruzamentoService {
  static const _designer = <String, String>{
    'labrador|poodle': 'Labradoodle',
    'golden|poodle': 'Goldendoodle',
    'cocker-spaniel|poodle': 'Cockapoo',
    'maltes|poodle': 'Maltipoo',
    'cavalier|poodle': 'Cavapoo',
    'dachshund|poodle': 'Doodie',
    'poodle|shih-tzu': 'Shih-Poo',
    'beagle|pug': 'Puggle',
    'husky-siberiano|lulu-da-pomerania': 'Pomsky',
    'chihuahua|dachshund': 'Chiweenie',
    'bulldog-frances|pug': 'Frug',
    'maltes|yorkshire': 'Morkie',
    'golden|labrador': 'Goldador',
    'husky-siberiano|labrador': 'Huskador',
  };

  static const _portes = ['Miniatura', 'Pequeno', 'Médio', 'Grande', 'Gigante'];
  static const _energias = ['Baixa', 'Média', 'Alta', 'Muito alta'];
  static const _pelagens = ['Curta', 'Média', 'Longa'];
  static const _bracicefalicos = {
    'bulldog-frances',
    'buldogue-ingles',
    'pug',
    'shih-tzu',
    'lhasa-apso',
  };
  static const _tracosConhecidos = [
    'docil',
    'inteligente',
    'ativo',
    'alegre',
    'calmo',
    'leal',
    'corajoso',
    'brincalhao',
    'independente',
    'teimoso',
    'gentil',
    'alerta',
    'afetuoso',
    'protetor',
  ];

  static PrevisaoCruzamento prever(
    RacaAnimal pai,
    RacaAnimal mae, {
    PerfilRaca? perfilPai,
    PerfilRaca? perfilMae,
  }) {
    if (pai.especie != mae.especie) {
      throw ArgumentError(
        'Cruzamento entre especies diferentes nao e suportado: '
        '${pai.especie.label} x ${mae.especie.label}.',
      );
    }
    final ids = [pai.id, mae.id]..sort();
    final chave = ids.join('|');
    final ehPura = pai.id == mae.id;

    final portePai = _faixaPorte(pai.porte);
    final porteMae = _faixaPorte(mae.porte);
    final porte = _faixaMedia(portePai, porteMae);
    final energia = _faixaMedia(
      _faixaEnergia(pai.nivelEnergia),
      _faixaEnergia(mae.nivelEnergia),
    );
    final diferencaPorte = (portePai.$2 - porteMae.$1).abs();

    // Peso: media das faixas + faixa provavel P10-P90.
    final pesoMin = _mediaNula(pai.pesoMinKg, mae.pesoMinKg);
    final pesoMax = _mediaNula(pai.pesoMaxKg, mae.pesoMaxKg);
    final mediaPai = _mediaFaixa(pai.pesoMinKg, pai.pesoMaxKg);
    final mediaMae = _mediaFaixa(mae.pesoMinKg, mae.pesoMaxKg);
    double? p10;
    double? p90;
    double? vidaMedia;
    if (mediaPai != null && mediaMae != null) {
      final medio = (mediaPai + mediaMae) / 2;
      final sigma =
          (((pesoMax ?? medio) - (pesoMin ?? medio)) / 4).abs() +
          (mediaPai - mediaMae).abs() / 4 +
          medio * 0.05;
      p10 = math.max(0.1, medio - 1.28 * sigma);
      p90 = medio + 1.28 * sigma;
    } else if (mediaPai != null || mediaMae != null) {
      final medio = mediaPai ?? mediaMae!;
      p10 = medio * 0.85;
      p90 = medio * 1.15;
    }
    final vidaPai = _numeros(pai.expectativaVida);
    final vidaMae = _numeros(mae.expectativaVida);
    if (vidaPai != null && vidaMae != null) {
      vidaMedia =
          ((vidaPai.min + vidaPai.max) / 2 + (vidaMae.min + vidaMae.max) / 2) /
          2;
    }

    final avisos = <String>[
      if (_bracicefalicos.contains(pai.id) && _bracicefalicos.contains(mae.id))
        'Ambos os pais sao braquicefalicos (focinho curto): atencao '
            'redobrada a respiracao e ao calor nos filhotes.',
      if (portePai.$1 >= 4 && porteMae.$1 >= 4)
        'Ambos gigantes: filhotes grandes pedem controle das '
            'articulacoes, alimentacao fracionada e espaco amplo.',
      if (diferencaPorte >= 3)
        'Diferenca grande de porte entre os pais: cruzamento '
            'geralmente nao recomendado (risco para a mae e filhotes).',
      if (energia.$1 >= 3 && energia.$2 >= 3)
        'Ambos de energia alta: os filhotes devem ser bem ativos; '
            'prepare exercicio e estimulo diarios.',
      if (pai.id == 'srd' || mae.id == 'srd')
        'Um dos pais e SRD (sem raca definida): a aparencia e o porte '
            'dos filhotes podem variar bastante.',
    ];

    return PrevisaoCruzamento(
      nomeSugerido: ehPura
          ? pai.nome
          : (_designer[chave] ?? '${pai.nome} x ${mae.nome}'),
      ehRacaPura: ehPura,
      portePrevisto: _rotuloFaixa(porte, _portes),
      pesoMinKg: pesoMin,
      pesoMaxKg: pesoMax,
      alturaMediaTexto: _mediaTexto(pai.alturaMedia, mae.alturaMedia, 'cm'),
      expectativaVidaTexto: _mediaTexto(
        pai.expectativaVida,
        mae.expectativaVida,
        'anos',
      ),
      nivelEnergiaPrevisto: _rotuloFaixa(energia, _energias),
      tracosComuns: _tracosComuns(pai, mae),
      temperamentoPai: pai.temperamento,
      temperamentoMae: mae.temperamento,
      avisos: avisos,
      personalidade: _personalidade(pai, mae, perfilPai, perfilMae, energia),
      porteProbabilidades: _distribuicaoOrdinal(
        _distribuicaoFaixa(portePai, _portes.length),
        _distribuicaoFaixa(porteMae, _portes.length),
        _portes,
      ),
      pelagemProbabilidades: _pelagemProbabilidades(
        pai,
        mae,
        perfilPai,
        perfilMae,
      ),
      coresProvaveis: _coresProvaveis(perfilPai, perfilMae),
      pesoP10Kg: p10,
      pesoP90Kg: p90,
      expectativaVidaMediaAnos: vidaMedia,
      riscosSaude: _riscos(perfilPai, perfilMae),
      chanceHipoalergenico: _chanceHipo(perfilPai, perfilMae),
    );
  }

  // ---- personalidade -----------------------------------------------------

  static List<TracoPrevisao> _personalidade(
    RacaAnimal pai,
    RacaAnimal mae,
    PerfilRaca? perfilPai,
    PerfilRaca? perfilMae,
    (int, int) energiaFaixa,
  ) {
    final tracos = <TracoPrevisao>[];

    void adicionar(String nome, int? valorPai, int? valorMae) {
      if (valorPai == null && valorMae == null) return;
      final valores = [valorPai, valorMae].whereType<int>().toList();
      final esperado = valores.reduce((a, b) => a + b) / valores.length;
      final spread = (valorPai != null && valorMae != null)
          ? math.max(10, (valorPai - valorMae).abs() / 2)
          : 15;
      tracos.add(
        TracoPrevisao(
          nome: nome,
          pai: valorPai,
          mae: valorMae,
          filhoEsperado: esperado,
          faixaMin: (esperado - spread).round().clamp(0, 100),
          faixaMax: (esperado + spread).round().clamp(0, 100),
        ),
      );
    }

    // Energia derivada do nivel catalogado (escala 0-3 -> 20/45/70/95).
    const escalaEnergia = [20, 45, 70, 95];
    int deFaixa((int, int) faixa) =>
        escalaEnergia[((faixa.$1 + faixa.$2) / 2).round().clamp(0, 3)];
    adicionar(
      'Energia',
      deFaixa(_faixaEnergia(pai.nivelEnergia)),
      deFaixa(_faixaEnergia(mae.nivelEnergia)),
    );
    adicionar(
      'Sociabilidade',
      perfilPai?.sociabilidade ?? _derivar(pai.temperamento, _sociais, 82, 35),
      perfilMae?.sociabilidade ?? _derivar(mae.temperamento, _sociais, 82, 35),
    );
    adicionar(
      'Facilidade de treinamento',
      perfilPai?.facilidadeTreino ??
          _derivar(pai.temperamento, _inteligentes, 92, 60),
      perfilMae?.facilidadeTreino ??
          _derivar(mae.temperamento, _inteligentes, 92, 60),
    );
    adicionar(
      'Independência',
      perfilPai?.independencia ??
          _derivar(pai.temperamento, _independentes, 82, 40),
      perfilMae?.independencia ??
          _derivar(mae.temperamento, _independentes, 82, 40),
    );
    adicionar(
      pai.especie == EspecieAnimal.coelho
          ? 'Alerta / territorialidade'
          : 'Instinto de guarda',
      perfilPai?.instintoGuarda ?? _derivar(pai.temperamento, _guarda, 85, 35),
      perfilMae?.instintoGuarda ?? _derivar(mae.temperamento, _guarda, 85, 35),
    );
    adicionar(
      'Vocalização',
      perfilPai?.vocalizacao ?? _derivar(pai.temperamento, _vocal, 70, 40),
      perfilMae?.vocalizacao ?? _derivar(mae.temperamento, _vocal, 70, 40),
    );
    return tracos;
  }

  static const _sociais = [
    'docil',
    'amigavel',
    'afetuoso',
    'gentil',
    'sociavel',
  ];
  static const _inteligentes = ['inteligente', 'obediente'];
  static const _independentes = ['independente', 'reservado', 'teimoso'];
  static const _guarda = ['protetor', 'guarda', 'corajoso', 'leal'];
  static const _vocal = ['vocal', 'late'];

  /// Fallback quando nao ha perfil: estima o escore pelas palavras do
  /// temperamento catalogado (null se nenhuma pista aparecer).
  static int? _derivar(
    String temperamento,
    List<String> chaves,
    int sePresente,
    int seAusente,
  ) {
    final texto = temperamento.toLowerCase();
    bool presente = false;
    for (final chave in chaves) {
      if (texto.contains(chave)) presente = true;
    }
    // Sem pista alguma, melhor nao inventar numero.
    return presente ? sePresente : null;
  }

  // ---- distribuicoes ordinais (porte, pelagem) ---------------------------

  static List<double> _distribuicaoFaixa((int, int) faixa, int total) {
    final dist = List<double>.filled(total, 0);
    final amplitude = faixa.$2 - faixa.$1 + 1;
    for (var i = faixa.$1; i <= faixa.$2; i++) {
      if (i >= 0 && i < total) dist[i] = 1 / amplitude;
    }
    return dist;
  }

  /// Media das distribuicoes dos pais + suavizacao (±1 categoria):
  /// filhotes variam em torno da media dos pais.
  static Map<String, double> _distribuicaoOrdinal(
    List<double> distPai,
    List<double> distMae,
    List<String> rotulos,
  ) {
    final total = rotulos.length;
    final media = [
      for (var i = 0; i < total; i++) (distPai[i] + distMae[i]) / 2,
    ];
    final suavizada = List<double>.generate(total, (i) {
      var valor = media[i] * 0.6;
      if (i > 0) valor += media[i - 1] * 0.2;
      if (i < total - 1) valor += media[i + 1] * 0.2;
      return valor;
    });
    final soma = suavizada.fold<double>(0, (a, b) => a + b);
    return {
      for (var i = 0; i < total; i++)
        if (suavizada[i] > 0.001) rotulos[i]: suavizada[i] / soma,
    };
  }

  static int? _categoriaPelagem(PerfilRaca? perfil, RacaAnimal raca) {
    final texto = (perfil?.pelagem ?? '').toLowerCase();
    if (texto.contains('longa')) return 2;
    if (texto.contains('média') || texto.contains('media')) return 1;
    if (texto.contains('curta')) return 0;
    if (texto.contains('variável') || texto.contains('variavel')) return null;
    final fallback = '${raca.descricao} ${raca.cuidados}'.toLowerCase();
    if (fallback.contains('pelagem longa') || fallback.contains('pelo longo')) {
      return 2;
    }
    if (fallback.contains('pelo curto') || fallback.contains('pelagem curta')) {
      return 0;
    }
    return null;
  }

  static Map<String, double> _pelagemProbabilidades(
    RacaAnimal pai,
    RacaAnimal mae,
    PerfilRaca? perfilPai,
    PerfilRaca? perfilMae,
  ) {
    final catPai = _categoriaPelagem(perfilPai, pai);
    final catMae = _categoriaPelagem(perfilMae, mae);
    if (catPai == null && catMae == null) return const {};
    List<double> dist(int? cat) {
      final d = [0.0, 0.0, 0.0];
      if (cat == null) return d; // pai sem dados nao pesa
      d[cat] = 1;
      return d;
    }

    final filhos = [catPai, catMae].whereType<int>().length;
    final distPai = dist(catPai);
    final distMae = dist(catMae);
    // Com um pai sem dados, o outro vale 100% da contribuicao.
    final media = [
      for (var i = 0; i < 3; i++)
        (distPai[i] + distMae[i]) /
            (filhos == 0 ? 1 : (catPai == null || catMae == null ? 1 : 2)),
    ];
    return _distribuicaoOrdinal(
      catPai == null ? media : distPai,
      catMae == null ? media : distMae,
      _pelagens,
    );
  }

  // ---- cores ----------------------------------------------------------------

  static Map<String, double> _coresProvaveis(
    PerfilRaca? perfilPai,
    PerfilRaca? perfilMae,
  ) {
    final resultado = <String, double>{};
    void somar(PerfilRaca? perfil) {
      if (perfil == null || perfil.cores.isEmpty) return;
      final peso = 0.5 / perfil.cores.length;
      for (final cor in perfil.cores) {
        resultado[cor] = (resultado[cor] ?? 0) + peso;
      }
    }

    somar(perfilPai);
    somar(perfilMae);
    final entradas = resultado.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entradas);
  }

  // ---- saude ------------------------------------------------------------------

  static List<RiscoPrevisao> _riscos(
    PerfilRaca? perfilPai,
    PerfilRaca? perfilMae,
  ) {
    String normalizar(String s) => s.toLowerCase().trim();
    final doPai = {
      for (final r in perfilPai?.riscosSaude ?? const <String>[])
        normalizar(r): r,
    };
    final daMae = {
      for (final r in perfilMae?.riscosSaude ?? const <String>[])
        normalizar(r): r,
    };
    final chaves = {...doPai.keys, ...daMae.keys};
    final riscos =
        [
          for (final chave in chaves)
            RiscoPrevisao(
              condicao: doPai[chave] ?? daMae[chave]!,
              nivel: (doPai.containsKey(chave) && daMae.containsKey(chave))
                  ? 'Alto'
                  : 'Moderado',
            ),
        ]..sort((a, b) {
          int peso(String nivel) => nivel == 'Alto' ? 0 : 1;
          return peso(a.nivel).compareTo(peso(b.nivel));
        });
    return riscos;
  }

  static String _chanceHipo(PerfilRaca? perfilPai, PerfilRaca? perfilMae) {
    if (perfilPai == null && perfilMae == null) return 'Desconhecida';
    final a = perfilPai?.hipoalergenico ?? false;
    final b = perfilMae?.hipoalergenico ?? false;
    return (a && b)
        ? 'Alta'
        : (a || b)
        ? 'Moderada'
        : 'Baixa';
  }

  // ---- utilidades de faixa/media -------------------------------------------

  static double? _mediaNula(double? a, double? b) =>
      (a != null && b != null) ? (a + b) / 2 : (a ?? b);

  static double? _mediaFaixa(double? min, double? max) {
    if (min != null && max != null) return (min + max) / 2;
    return min ?? max;
  }

  static ({double min, double max})? _numeros(String texto) {
    final valores = RegExp(r'\d+(?:[.,]\d+)?')
        .allMatches(texto)
        .map((m) => double.tryParse(m.group(0)!.replaceAll(',', '.')) ?? 0)
        .toList();
    if (valores.isEmpty) return null;
    // So os dois primeiros numeros valem (ex.: altura de coelho traz
    // comprimento e depois as orelhas; vale a faixa do comprimento).
    return (
      min: valores.first,
      max: valores.length > 1 ? valores[1] : valores.first,
    );
  }

  static String _mediaTexto(String a, String b, String unidade) {
    final fa = _numeros(a);
    final fb = _numeros(b);
    if (fa == null && fb == null) return 'Variavel';
    final min = _mediaNula(fa?.min, fb?.min);
    final max = _mediaNula(fa?.max, fb?.max);
    if (min == null || max == null) return 'Variavel';
    if (min == max) return '${_fmt(min)} $unidade';
    return '${_fmt(min)} a ${_fmt(max)} $unidade';
  }

  static String _fmt(double v) =>
      (v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1)).replaceAll(
        '.',
        ',',
      );

  static (int, int) _faixaPorte(String porte) {
    final texto = porte.toLowerCase();
    final niveis = <int>[
      if (texto.contains('miniatura')) 0,
      if (texto.contains('pequeno')) 1,
      if (texto.contains('medio') || texto.contains('médio')) 2,
      if (texto.contains('grande')) 3,
      if (texto.contains('gigante')) 4,
    ];
    if (niveis.isEmpty) return (2, 2);
    return (
      niveis.reduce((a, b) => a < b ? a : b),
      niveis.reduce((a, b) => a > b ? a : b),
    );
  }

  static (int, int) _faixaEnergia(String energia) {
    final texto = energia.toLowerCase();
    final niveis = <int>[
      if (texto.contains('baixa')) 0,
      if (texto.contains('media') || texto.contains('média')) 1,
      if (texto.contains('alta')) 2,
    ];
    if (texto.contains('muito alta')) niveis.add(3);
    if (niveis.isEmpty) return (1, 1);
    return (
      niveis.reduce((a, b) => a < b ? a : b),
      niveis.reduce((a, b) => a > b ? a : b),
    );
  }

  static (int, int) _faixaMedia((int, int) a, (int, int) b) =>
      (((a.$1 + b.$1) / 2).round(), ((a.$2 + b.$2) / 2).round());

  static String _rotuloFaixa((int, int) faixa, List<String> rotulos) {
    final min = faixa.$1.clamp(0, rotulos.length - 1);
    final max = faixa.$2.clamp(0, rotulos.length - 1);
    return min == max ? rotulos[min] : '${rotulos[min]} a ${rotulos[max]}';
  }

  static List<String> _tracosComuns(RacaAnimal pai, RacaAnimal mae) {
    final textoPai = pai.temperamento.toLowerCase();
    final textoMae = mae.temperamento.toLowerCase();
    return [
      for (final traco in _tracosConhecidos)
        if (textoPai.contains(traco) || textoMae.contains(traco))
          traco[0].toUpperCase() + traco.substring(1),
    ];
  }
}
