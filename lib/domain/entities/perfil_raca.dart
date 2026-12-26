/// Perfil comportamental/fisico estruturado de uma raca (0-100),
/// usado pelo CruzamentoService para prever personalidade e
/// caracteristicas dos filhotes de forma probabilistica.
/// Dados de referencia em data/catalogo/perfis_racas.dart.
class PerfilRaca {
  const PerfilRaca({
    this.sociabilidade,
    this.facilidadeTreino,
    this.independencia,
    this.instintoGuarda,
    this.vocalizacao,
    this.pelagem = 'Desconhecida',
    this.cores = const [],
    this.riscosSaude = const [],
    this.hipoalergenico = false,
  });

  /// 0 (reservado) a 100 (ama todos).
  final int? sociabilidade;

  /// 0 (teimoso) a 100 (aprende tudo rapido).
  final int? facilidadeTreino;

  /// 0 (grudado) a 100 (faz tudo sozinho).
  final int? independencia;

  /// 0 (nenhum) a 100 (guardiao nato).
  final int? instintoGuarda;

  /// 0 (silencioso) a 100 (late o tempo todo).
  final int? vocalizacao;

  /// Comprimento/tipo predominante: Curta, Media, Longa, Dupla...
  final String pelagem;

  /// Cores predominantes da raca (ex.: Preto, Amarelo, Chocolate).
  final List<String> cores;

  /// Condicoes de saude predispostas da raca.
  final List<String> riscosSaude;

  final bool hipoalergenico;
}
