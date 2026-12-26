import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/conversao_viewmodel.dart';
import '../widgets/empty_state.dart';

/// Conversao de imagem em Base64: foto da camera ou da galeria do
/// dispositivo, previa da imagem e do texto convertido, com copia
/// para a area de transferencia (texto completo, nao so a previa).
class ConversaoPage extends StatelessWidget {
  const ConversaoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ConversaoViewModel(),
      child: const _ConversaoView(),
    );
  }
}

class _ConversaoView extends StatelessWidget {
  const _ConversaoView();

  Future<void> _copiar(BuildContext context) async {
    final vm = context.read<ConversaoViewModel>();
    await Clipboard.setData(ClipboardData(text: vm.textoConvertido));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copiado: ${vm.tamanhoBase64} caracteres em '
          '${vm.formato == FormatoConversao.dataUri ? 'Data URI' : 'Base64'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConversaoViewModel>();

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 240,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: vm.temImagem
                    ? Image.memory(vm.imagemBytes!, fit: BoxFit.contain)
                    : const EmptyState(
                        icon: Icons.image_outlined,
                        message:
                            'Nenhuma imagem selecionada.\n'
                            'Tire uma foto ou escolha da galeria para converter em Base64.',
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: vm.capturarFoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: vm.escolherDaGaleria,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeria'),
                  ),
                ),
              ],
            ),
            if (vm.errorMessage != null) ...[
              const SizedBox(height: 12),
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(vm.errorMessage!),
                ),
              ),
            ],
            if (vm.temImagem) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Arquivo: ${vm.nomeArquivo}'),
                      Text('Tipo: ${vm.mimeType}'),
                      Text('Tamanho original: ${vm.tamanhoOriginalFormatado}'),
                      Text('Tamanho Base64: ${vm.tamanhoBase64} caracteres'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<FormatoConversao>(
                segments: const [
                  ButtonSegment(
                    value: FormatoConversao.base64Puro,
                    icon: Icon(Icons.code),
                    label: Text('Base64'),
                  ),
                  ButtonSegment(
                    value: FormatoConversao.dataUri,
                    icon: Icon(Icons.link),
                    label: Text('Data URI'),
                  ),
                ],
                selected: {vm.formato},
                onSelectionChanged: (selecao) =>
                    vm.definirFormato(selecao.first),
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(
                    vm.previaTexto,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              if (vm.previaTruncada)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Previa truncada para nao travar a tela — o botao Copiar '
                    'copia o texto completo.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _copiar(context),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copiar Base64'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: vm.limpar,
                    icon: const Icon(Icons.clear),
                    label: const Text('Limpar'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
