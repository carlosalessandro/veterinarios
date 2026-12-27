import 'package:flutter/foundation.dart';

import '../../core/config/app_environment.dart';
import '../../core/config/database_config.dart';
import '../../data/services/database_config_store.dart';
import '../../data/services/postgres_connection_tester.dart';

/// ViewModel da tela Configuracoes: escolha do banco (SQLite x
/// PostgreSQL), connection string, teste de conexao e persistencia.
class ConfiguracaoViewModel extends ChangeNotifier {
  ConfiguracaoViewModel({
    required DatabaseConfigStore store,
    required PostgresConnectionTester tester,
    required DatabaseConfig inicial,
  }) : _store = store,
       _tester = tester,
       _tipo = inicial.type,
       _connectionString = inicial.postgresConnectionString;

  final DatabaseConfigStore _store;
  final PostgresConnectionTester _tester;

  AppDatabaseType _tipo;
  String _connectionString;
  bool _testando = false;
  bool _salvando = false;
  bool _temConfigSalva = false;
  String? _mensagem;
  bool _mensagemEhErro = false;

  AppDatabaseType get tipo => _tipo;
  String get connectionString => _connectionString;
  bool get isTesting => _testando;
  bool get isSaving => _salvando;
  bool get temConfigSalva => _temConfigSalva;
  String? get mensagem => _mensagem;
  bool get mensagemEhErro => _mensagemEhErro;

  void definirTipo(AppDatabaseType tipo) {
    _tipo = tipo;
    _mensagem = null;
    notifyListeners();
  }

  void definirConnectionString(String valor) {
    _connectionString = valor;
  }

  Future<void> carregarSalva() async {
    _temConfigSalva = await _store.load() != null;
    notifyListeners();
  }

  String? _validar(String connStr) {
    if (_tipo == AppDatabaseType.sqlite) return null;
    final uri = Uri.tryParse(connStr.trim());
    if (uri == null ||
        !(uri.scheme == 'postgresql' || uri.scheme == 'postgres') ||
        uri.host.isEmpty ||
        uri.pathSegments.isEmpty) {
      return 'Connection string invalida. Use: '
          'postgresql://usuario:senha@host:5432/banco';
    }
    return null;
  }

  void _avisar(String texto, {bool erro = false}) {
    _mensagem = texto;
    _mensagemEhErro = erro;
    notifyListeners();
  }

  /// Testa a connection string digitada sem salvar/trocar nada.
  Future<bool> testarConexao() async {
    if (_tipo == AppDatabaseType.sqlite) {
      _avisar('SQLite nao precisa de teste: e o arquivo local do app.');
      return true;
    }
    final erroValidacao = _validar(_connectionString);
    if (erroValidacao != null) {
      _avisar(erroValidacao, erro: true);
      return false;
    }
    _testando = true;
    _mensagem = null;
    notifyListeners();
    try {
      final resultado = await _tester.testar(_connectionString);
      _avisar(resultado);
      return true;
    } on ConexaoException catch (e) {
      _avisar(e.message, erro: true);
      return false;
    } catch (e) {
      _avisar('Falha ao testar a conexao: $e', erro: true);
      return false;
    } finally {
      _testando = false;
      notifyListeners();
    }
  }

  /// Salva tipo + connection string no dispositivo (vale na
  /// proxima abertura/reinicio do app).
  Future<bool> salvar() async {
    final erroValidacao = _validar(_connectionString);
    if (erroValidacao != null) {
      _avisar(erroValidacao, erro: true);
      return false;
    }
    _salvando = true;
    notifyListeners();
    try {
      await _store.save(
        DatabaseConfig(
          type: _tipo,
          postgresConnectionString: _tipo == AppDatabaseType.postgres
              ? _connectionString.trim()
              : '',
        ),
      );
      _temConfigSalva = true;
      _avisar('Configuracao salva neste dispositivo.');
      return true;
    } catch (e) {
      _avisar('Erro ao salvar a configuracao: $e', erro: true);
      return false;
    } finally {
      _salvando = false;
      notifyListeners();
    }
  }

  /// Remove a configuracao salva (volta ao padrao da compilacao).
  Future<void> limparSalva() async {
    await _store.clear();
    _temConfigSalva = false;
    _avisar('Configuracao salva removida. Reinicie para usar o padrao.');
  }
}
