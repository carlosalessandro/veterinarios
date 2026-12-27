import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_environment.dart';
import '../../../core/di/app_dependencies.dart';
import '../../../data/services/database_config_store.dart';
import '../../viewmodels/configuracao_viewmodel.dart';
import '../widgets/app_text_field.dart';

/// Configuracoes do app: banco de dados (SQLite local ou PostgreSQL
/// via connection string, salva no dispositivo) e IA local (Ollama).
class ConfiguracaoPage extends StatelessWidget {
  const ConfiguracaoPage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ConfiguracaoViewModel(
        store: DatabaseConfigStore(),
        tester: dependencies.postgresConnectionTester,
        inicial: dependencies.databaseConfig,
      )..carregarSalva(),
      child: _ConfiguracaoView(dependencies: dependencies),
    );
  }
}

class _ConfiguracaoView extends StatefulWidget {
  const _ConfiguracaoView({required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<_ConfiguracaoView> createState() => _ConfiguracaoViewState();
}

class _ConfiguracaoViewState extends State<_ConfiguracaoView> {
  late final TextEditingController _connController;
  late final TextEditingController _ollamaUrlController;
  late final TextEditingController _ollamaModeloController;
  bool _mostrarSenha = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<ConfiguracaoViewModel>();
    _connController = TextEditingController(text: vm.connectionString)
      ..addListener(() => vm.definirConnectionString(_connController.text));
    final ollama = widget.dependencies.ollamaVisionService;
    _ollamaUrlController = TextEditingController(text: ollama.baseUrl);
    _ollamaModeloController = TextEditingController(text: ollama.model);
  }

  @override
  void dispose() {
    _connController.dispose();
    _ollamaUrlController.dispose();
    _ollamaModeloController.dispose();
    super.dispose();
  }

  Future<void> _salvarEReiniciar() async {
    final vm = context.read<ConfiguracaoViewModel>();
    final ok = await vm.salvar();
    if (!mounted || !ok) return;

    final reiniciar = widget.dependencies.onRestartApp;
    if (reiniciar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configuracao salva. Reinicie o app para aplicar.'),
        ),
      );
      return;
    }
    final aplicarAgora = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aplicar agora?'),
        content: const Text(
          'A configuracao foi salva neste dispositivo. Reiniciar o app '
          'agora para usa-la? (Os dados da sessao atual serao fechados.)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Depois'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reiniciar app'),
          ),
        ],
      ),
    );
    if (aplicarAgora == true) await reiniciar();
  }

  Future<void> _limparEReiniciar() async {
    final vm = context.read<ConfiguracaoViewModel>();
    await vm.limparSalva();
    if (!mounted) return;
    final reiniciar = widget.dependencies.onRestartApp;
    if (reiniciar != null) await reiniciar();
  }

  void _salvarOllama() {
    final ollama = widget.dependencies.ollamaVisionService;
    ollama.baseUrl = _ollamaUrlController.text.trim().replaceAll(
      RegExp(r'/$'),
      '',
    );
    ollama.model = _ollamaModeloController.text.trim();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Configuracao da IA salva.')));
  }

  Widget _titulo(BuildContext context, String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      texto,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConfiguracaoViewModel>();
    final deps = widget.dependencies;
    final usandoPostgres = vm.tipo == AppDatabaseType.postgres;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.storage_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Banco em uso nesta sessao',
                          style: TextStyle(fontSize: 12),
                        ),
                        Text(
                          deps.databaseConfig.descricaoMascarada,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _titulo(context, 'Banco de dados'),
          Card(
            child: RadioGroup<AppDatabaseType>(
              groupValue: vm.tipo,
              onChanged: (tipo) =>
                  vm.definirTipo(tipo ?? AppDatabaseType.sqlite),
              child: Column(
                children: [
                  const RadioListTile<AppDatabaseType>(
                    value: AppDatabaseType.sqlite,
                    title: Text('SQLite (local no dispositivo)'),
                    subtitle: Text(
                      'Arquivo veterinario.db — padrao de desenvolvimento, sem servidor',
                    ),
                  ),
                  const RadioListTile<AppDatabaseType>(
                    value: AppDatabaseType.postgres,
                    title: Text('PostgreSQL (servidor)'),
                    subtitle: Text('Conecta usando a connection string abaixo'),
                  ),
                ],
              ),
            ),
          ),
          if (usandoPostgres && kIsWeb) ...[
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber),
              ),
              padding: const EdgeInsets.all(12),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No navegador (Edge/Chrome) nao e possivel conectar '
                      'direto ao PostgreSQL: o browser nao abre socket TCP. '
                      'Teste e use esta configuracao no celular Android '
                      'ou no desktop.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (usandoPostgres) ...[
            const SizedBox(height: 12),
            AppTextField(
              label: 'Connection string do PostgreSQL',
              controller: _connController,
              icon: Icons.link,
              // Sempre 1 linha: campo mascarado nao pode ser multiline.
              maxLines: 1,
              obscureText: !_mostrarSenha,
              suffixIcon: IconButton(
                icon: Icon(
                  _mostrarSenha
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () => setState(() => _mostrarSenha = !_mostrarSenha),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Formato: postgresql://usuario:senha@host:5432/banco?sslmode=require',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Com SQLite nao e preciso servidor nem connection string. '
                'Os dados ficam no arquivo local do aparelho.',
              ),
            ),
          if (vm.mensagem != null) ...[
            const SizedBox(height: 12),
            Card(
              color: vm.mensagemEhErro
                  ? Theme.of(context).colorScheme.errorContainer
                  : Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      vm.mensagemEhErro
                          ? Icons.error_outline
                          : Icons.check_circle_outline,
                      color: vm.mensagemEhErro ? null : Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(vm.mensagem!)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              if (usandoPostgres) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: vm.isTesting ? null : vm.testarConexao,
                    icon: vm.isTesting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_find_outlined),
                    label: const Text('Testar conexao'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: vm.isSaving ? null : _salvarEReiniciar,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Salvar e reiniciar'),
                ),
              ),
            ],
          ),
          if (vm.temConfigSalva) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _limparEReiniciar,
                icon: const Icon(Icons.delete_outline),
                label: const Text(
                  'Remover configuracao salva (voltar ao padrao)',
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber),
            ),
            padding: const EdgeInsets.all(12),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber, color: Colors.amber),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'A connection string (com a senha) fica salva apenas '
                    'neste dispositivo. Use um usuario restrito do banco '
                    'e, em producao, sslmode=require — conexao direta do '
                    'app ao PostgreSQL expoe a credencial; o desenho '
                    'ideal e um backend entre app e banco.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _titulo(context, 'IA local (Ollama)'),
          AppTextField(
            label: 'Endereco do servidor Ollama',
            controller: _ollamaUrlController,
            icon: Icons.link,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Modelo de visao',
            controller: _ollamaModeloController,
            icon: Icons.psychology_outlined,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _salvarOllama,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Salvar IA (sem reiniciar)'),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Usado pela tela Identificacao. No emulador Android: '
              'http://10.0.2.2:11434; no celular: IP do PC na mesma rede.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
