import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../domain/entities/previsao_cruzamento.dart';
import '../../../domain/entities/raca_animal.dart';
import '../../viewmodels/multiraca_viewmodel.dart';
import '../catalogo/widgets/raca_image.dart';

/// Multiraca: cruzamento de racas por arrastar e soltar (drag-and-drop).
/// Arraste uma raca para o campo do Pai e outra para o da Mae
/// (ou toque numa raca e escolha o papel) e veja a previsao
/// probabilistica — personalidade, porte, peso, pelagem, cores e saude.
class MultiracaPage extends StatelessWidget {
  const MultiracaPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MultiracaViewModel(dependencies.racaRepository)..load(),
      child: const _MultiracaView(),
    );
  }
}

class _MultiracaView extends StatelessWidget {
  const _MultiracaView();

  void _escolherPapel(BuildContext context, RacaAnimal raca) {
    final vm = context.read<MultiracaViewModel>();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.man_outlined),
              title: Text('Usar ${raca.nome} como pai'),
              onTap: () {
                vm.definirPai(raca);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.woman_outlined),
              title: Text('Usar ${raca.nome} como mae'),
              onTap: () {
                vm.definirMae(raca);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tileRaca(BuildContext context, RacaAnimal raca) {
    final conteudo = Column(
      children: [
        SizedBox(height: 64, child: RacaImage(assetPath: raca.imagem)),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            raca.nome,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
    return Draggable<RacaAnimal>(
      data: raca,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: 130, child: conteudo),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: conteudo),
      child: InkWell(
        onTap: () => _escolherPapel(context, raca),
        borderRadius: BorderRadius.circular(12),
        child: conteudo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MultiracaViewModel>();
    final previsao = vm.previsao;

    return Scaffold(
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<EspecieAnimal>(
                  segments: const [
                    ButtonSegment(
                      value: EspecieAnimal.cachorro,
                      icon: Icon(Icons.pets),
                      label: Text('Cachorros'),
                    ),
                    ButtonSegment(
                      value: EspecieAnimal.coelho,
                      icon: Icon(Icons.pets),
                      label: Text('Coelhos'),
                    ),
                  ],
                  selected: {vm.especie},
                  onSelectionChanged: (selecao) =>
                      vm.definirEspecie(selecao.first),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cruzamentos apenas entre ${vm.especie.label}s — as listas nao se misturam.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _DropZone(
                        titulo: 'Pai',
                        cor: Colors.blue,
                        raca: vm.pai,
                        onAceitar: vm.definirPai,
                        onRemover: vm.removerPai,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 64),
                      child: Icon(Icons.favorite, color: Colors.pink),
                    ),
                    Expanded(
                      child: _DropZone(
                        titulo: 'Mae',
                        cor: Colors.pink,
                        raca: vm.mae,
                        onAceitar: vm.definirMae,
                        onRemover: vm.removerMae,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (previsao != null)
                  _ResultadoCruzamento(vm: vm, previsao: previsao)
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        vm.pai == null && vm.mae == null
                            ? 'Arraste uma raca para o campo do Pai e outra para o da Mae para ver a previsao do cruzamento.'
                            : 'Falta ${vm.pai == null ? 'o pai' : 'a mae'}: arraste mais uma raca para completar o cruzamento.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                if (vm.temAmbos) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: vm.limpar,
                      icon: const Icon(Icons.clear),
                      label: const Text('Limpar cruzamento'),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Racas disponiveis (arraste ou toque)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: vm.racas.length,
                  itemBuilder: (context, index) {
                    final raca = vm.racas[index];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: _tileRaca(context, raca),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

/// Resultado probabilistico completo do cruzamento.
class _ResultadoCruzamento extends StatelessWidget {
  const _ResultadoCruzamento({required this.vm, required this.previsao});

  final MultiracaViewModel vm;
  final PrevisaoCruzamento previsao;

  static const _corPai = Colors.blue;
  static const _corMae = Colors.pink;

  Widget _tituloSecao(BuildContext context, String texto) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(
      texto,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    ),
  );

  Widget _resumoItem(String rotulo, String valor, String? sub) => Builder(
    builder: (context) => Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(rotulo, style: const TextStyle(fontSize: 11)),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          if (sub != null) Text(sub, style: const TextStyle(fontSize: 11)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = previsao;
    final porteTop = p.porteMaisProvavel;
    final porteTopPct = porteTop == null
        ? ''
        : ' (${(p.porteProbabilidades[porteTop]! * 100).round()}%)';
    final pelagemTop = p.pelagemMaisProvavel;
    final pelagemTopPct = pelagemTop == null
        ? ''
        : ' (${(p.pelagemProbabilidades[pelagemTop]! * 100).round()}%)';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.favorite, color: Colors.pink, size: 36),
            const SizedBox(height: 4),
            Text(
              p.nomeSugerido,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              p.ehRacaPura
                  ? 'Filhotes de raca pura (mesma raca nos dois pais)'
                  : 'Previsao probabilistica do cruzamento',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 10,
                    decoration: const BoxDecoration(
                      color: _corPai,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(6),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 10,
                    decoration: const BoxDecoration(
                      color: _corMae,
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${vm.pai!.nome} ~50%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                Expanded(
                  child: Text(
                    '~50% ${vm.mae!.nome}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),

            // ---- Resumo provavel --------------------------------------
            _tituloSecao(context, 'Resumo provavel dos filhotes'),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.1,
              children: [
                _resumoItem(
                  'Porte mais provavel',
                  '${p.porteMaisProvavel ?? p.portePrevisto}$porteTopPct',
                  p.portePrevisto,
                ),
                _resumoItem(
                  'Peso adulto provavel',
                  p.faixaPesoProvavel,
                  'media dos pais: ${p.faixaPeso}',
                ),
                _resumoItem('Altura media', p.alturaMediaTexto, null),
                _resumoItem(
                  'Expectativa de vida',
                  p.expectativaVidaMediaAnos == null
                      ? p.expectativaVidaTexto
                      : '${p.expectativaVidaMediaAnos!.toStringAsFixed(0)} anos (media)',
                  p.expectativaVidaTexto,
                ),
                _resumoItem('Energia', p.nivelEnergiaPrevisto, null),
                _resumoItem(
                  'Pelagem mais provavel',
                  '${p.pelagemMaisProvavel ?? '—'}$pelagemTopPct',
                  null,
                ),
              ],
            ),

            // ---- Personalidade ----------------------------------------
            if (p.personalidade.isNotEmpty) ...[
              _tituloSecao(context, 'Personalidade'),
              const Text(
                'Cada barra compara pai, mae e a faixa provavel do filhote (escores 0-100).',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              for (final traco in p.personalidade) _TracoBarra(traco: traco),
            ],

            // ---- Distribuicoes -----------------------------------------
            if (p.porteProbabilidades.isNotEmpty) ...[
              _tituloSecao(context, 'Distribuicao de porte'),
              Row(
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 34,
                        sections: [
                          for (final e in p.porteProbabilidades.entries)
                            PieChartSectionData(
                              value: e.value * 100,
                              color: _corPorPorte(e.key),
                              radius: 42,
                              showTitle: false,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final e in p.porteProbabilidades.entries)
                          _ProbabilidadeLinha(
                            rotulo: e.key,
                            probabilidade: e.value,
                            cor: _corPorPorte(e.key),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            if (p.pelagemProbabilidades.isNotEmpty) ...[
              _tituloSecao(context, 'Comprimento da pelagem'),
              for (final e in p.pelagemProbabilidades.entries)
                _ProbabilidadeLinha(
                  rotulo: 'Pelagem ${e.key.toLowerCase()}',
                  probabilidade: e.value,
                  cor: Colors.teal,
                ),
            ],
            if (p.coresProvaveis.isNotEmpty) ...[
              _tituloSecao(context, 'Cores provaveis'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final e in p.coresProvaveis.entries)
                    Chip(label: Text('${e.key} ${(e.value * 100).round()}%')),
                ],
              ),
            ],

            // ---- Saude --------------------------------------------------
            _tituloSecao(context, 'Saude e bem-estar'),
            Text('Chance de pelagem hipoalergenica: ${p.chanceHipoalergenico}'),
            if (p.riscosSaude.isEmpty)
              const Text(
                'Sem dados de perfil de saude para este cruzamento.',
                style: TextStyle(fontSize: 12),
              )
            else
              for (final risco in p.riscosSaude)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.medical_services_outlined,
                        size: 18,
                        color: risco.nivel == 'Alto'
                            ? Colors.red
                            : Colors.amber.shade800,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(risco.condicao)),
                      Chip(
                        label: Text(risco.nivel),
                        labelStyle: TextStyle(
                          color: risco.nivel == 'Alto'
                              ? Colors.red
                              : Colors.amber.shade900,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

            // ---- Temperamento textual -----------------------------------
            if (p.tracosComuns.isNotEmpty) ...[
              _tituloSecao(context, 'Tracos de temperamento provaveis'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final traco in p.tracosComuns) Chip(label: Text(traco)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Pai: ${p.temperamentoPai}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Mae: ${p.temperamentoMae}',
              style: const TextStyle(fontSize: 12),
            ),

            if (p.avisos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final aviso in p.avisos)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(aviso)),
                        ],
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Modelo probabilistico baseado no padrao racial dos pais '
              '(nao e teste genetico). A variacao individual e alta: '
              'confirme com o criador/veterinario e exames de saude dos pais.',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Color _corPorPorte(String porte) => switch (porte) {
    'Miniatura' => const Color(0xFF81D4FA),
    'Pequeno' => const Color(0xFF2196F3),
    'Médio' => const Color(0xFF2E7D5B),
    'Grande' => const Color(0xFFFF9800),
    _ => const Color(0xFF9C27B0),
  };
}

/// Linha de probabilidade (rotulo + barra + %).
class _ProbabilidadeLinha extends StatelessWidget {
  const _ProbabilidadeLinha({
    required this.rotulo,
    required this.probabilidade,
    required this.cor,
  });

  final String rotulo;
  final double probabilidade;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 86, child: Text(rotulo)),
          Expanded(
            child: LinearProgressIndicator(
              value: probabilidade.clamp(0, 1),
              color: cor,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 40, child: Text('${(probabilidade * 100).round()}%')),
        ],
      ),
    );
  }
}

/// Barra de um traço de personalidade: faixa do filhote + marcadores
/// do pai (azul) e da mãe (rosa).
class _TracoBarra extends StatelessWidget {
  const _TracoBarra({required this.traco});

  final TracoPrevisao traco;

  Widget _marcador(double valor, Color cor, double largura) {
    var left = valor / 100 * largura - 6;
    if (left < 0) left = 0;
    if (left > largura - 12) left = largura - 12;
    return Positioned(
      left: left,
      top: 3,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: cor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  traco.nome,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                'Filho ~${traco.filhoEsperado.round()}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              final largura = constraints.maxWidth;
              return SizedBox(
                height: 18,
                child: Stack(
                  children: [
                    Positioned(
                      top: 8,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: traco.faixaMin / 100 * largura,
                      width: (traco.faixaMax - traco.faixaMin) / 100 * largura,
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: primario.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    if (traco.pai != null)
                      _marcador(traco.pai!.toDouble(), Colors.blue, largura),
                    if (traco.mae != null)
                      _marcador(traco.mae!.toDouble(), Colors.pink, largura),
                    _marcador(traco.filhoEsperado, primario, largura),
                  ],
                ),
              );
            },
          ),
          Text(
            [
              if (traco.pai != null) 'Pai ${traco.pai}',
              if (traco.mae != null) 'Mae ${traco.mae}',
              'faixa ${traco.faixaMin}-${traco.faixaMax}',
            ].join(' · '),
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Campo de destino do arrastar-e-soltar (Pai ou Mae).
class _DropZone extends StatelessWidget {
  const _DropZone({
    required this.titulo,
    required this.cor,
    required this.raca,
    required this.onAceitar,
    required this.onRemover,
  });

  final String titulo;
  final Color cor;
  final RacaAnimal? raca;
  final ValueChanged<RacaAnimal> onAceitar;
  final VoidCallback onRemover;

  @override
  Widget build(BuildContext context) {
    return DragTarget<RacaAnimal>(
      onAcceptWithDetails: (detalhes) => onAceitar(detalhes.data),
      builder: (context, candidateData, rejectedData) {
        final destacado = candidateData.isNotEmpty;
        return Container(
          height: 180,
          decoration: BoxDecoration(
            color: destacado
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: destacado
                  ? Theme.of(context).colorScheme.primary
                  : cor.withValues(alpha: 0.5),
              width: destacado ? 3 : 1.5,
            ),
          ),
          child: raca == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.drag_indicator, color: cor, size: 36),
                    const SizedBox(height: 8),
                    Text(
                      titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: cor,
                        fontSize: 16,
                      ),
                    ),
                    const Text(
                      'Arraste uma raca aqui',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                )
              : Stack(
                  children: [
                    Column(
                      children: [
                        Expanded(child: RacaImage(assetPath: raca!.imagem)),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            raca!.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          titulo,
                          style: TextStyle(color: cor, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Remover',
                        onPressed: onRemover,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
