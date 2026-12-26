import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../viewmodels/identificacao_viewmodel.dart';
import '../widgets/app_text_field.dart';
import '../widgets/empty_state.dart';

/// Identificacao do animal por foto: camera/galeria do dispositivo ->
/// IA local (Ollama, offline) -> especie, raca e peso estimado em kg.
class IdentificacaoPage extends StatelessWidget {
  const IdentificacaoPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => IdentificacaoViewModel(dependencies.ollamaVisionService),
      child: const _IdentificacaoView(),
    );
  }
}

class _IdentificacaoView extends StatefulWidget {
  const _IdentificacaoView();

  @override
  State<_IdentificacaoView> createState() => _IdentificacaoViewState();
}

class _IdentificacaoViewState extends State<_IdentificacaoView> {
  late final TextEditingController _urlController;
  late final TextEditingController _modeloController;

  @override
  void initState() {
    super.initState();
    final vm = context.read<IdentificacaoViewModel>();
    _urlController = TextEditingController(text: vm.ollamaBaseUrl);
    _modeloController = TextEditingController(text: vm.ollamaModel);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _modeloController.dispose();
    super.dispose();
  }

  void _analisar() {
    final vm = context.read<IdentificacaoViewModel>();
    vm.configurar(baseUrl: _urlController.text, model: _modeloController.text);
    vm.analisar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<IdentificacaoViewModel>();
    final resultado = vm.resultado;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---- Foto -------------------------------------------------
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 260,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: vm.temImagem
                    ? Image.memory(vm.imagemBytes!, fit: BoxFit.cover)
                    : const EmptyState(
                        icon: Icons.photo_camera_outlined,
                        message:
                            'Nenhuma foto ainda.\nTire uma foto do animal ou escolha da galeria.',
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: vm.isAnalyzing ? null : vm.capturarFoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: vm.isAnalyzing ? null : vm.escolherDaGaleria,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeria'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: (!vm.temImagem || vm.isAnalyzing) ? null : _analisar,
              icon: const Icon(Icons.pets_outlined),
              label: Text(
                vm.isAnalyzing ? 'Analisando com IA...' : 'Identificar animal',
              ),
            ),
            if (vm.isAnalyzing) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 8),
              const Text(
                'Enviando ao Ollama local. Modelos de visao podem levar '
                'de alguns segundos a minutos.',
                textAlign: TextAlign.center,
              ),
            ],
            if (vm.errorMessage != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(vm.errorMessage!),
                ),
              ),
            ],

            // ---- Resultado --------------------------------------------
            if (resultado != null) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.pets),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              resultado.raca.isEmpty
                                  ? 'Raca nao identificada'
                                  : resultado.raca,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      if (resultado.especie.isNotEmpty)
                        Text('Especie: ${resultado.especie}'),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.monitor_weight_outlined),
                          const SizedBox(width: 8),
                          Text(
                            'Peso estimado: ${resultado.faixaPeso}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      if (resultado.porte.isNotEmpty)
                        Text('Porte: ${resultado.porte}'),
                      if (resultado.corPredominante.isNotEmpty)
                        Text('Cor predominante: ${resultado.corPredominante}'),
                      if (resultado.caracteristicas.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(resultado.caracteristicas),
                      ],
                      if (resultado.confianca != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Confianca da IA: '
                          '${(resultado.confianca! * 100).round()}%',
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: resultado.confianca),
                      ],
                      if (resultado.observacoes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          resultado.observacoes,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Aviso: o peso e uma estimativa automatica a partir de '
                    'uma unica foto (raca/porte/condicao corporal) e pode '
                    'variar bastante. Confirme pesando o animal e com o '
                    'veterinario.',
                  ),
                ),
              ),
            ],

            // ---- Configuracao do Ollama --------------------------------
            const SizedBox(height: 16),
            ExpansionTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Configuracao do Ollama (offline)'),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Endereco do servidor',
                        controller: _urlController,
                        icon: Icons.link,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Modelo de visao',
                        controller: _modeloController,
                        icon: Icons.psychology_outlined,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No PC: http://localhost:11434\n'
                        'Emulador Android: http://10.0.2.2:11434\n'
                        'Celular fisico: http://IP-DO-PC (mesma rede Wi-Fi)\n'
                        'Instale com: ollama pull llama3.2-vision',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
