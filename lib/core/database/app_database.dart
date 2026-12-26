/// Contrato unico de acesso a banco.
///
/// As telas, ViewModels, repositorios e datasources dependem apenas desta
/// interface. Existem duas realizacoes intercambiaveis:
///  - SQLiteAppDatabase    (dev, arquivo local no dispositivo)
///  - PostgresAppDatabase  (producao, servidor PostgreSQL)
///
/// O SQL usa placeholders `?` (estilo SQLite); a realizacao PostgreSQL
/// traduz para `$1, $2...` internamente. Amanha, uma terceira realizacao
/// (ex.: API REST) pode ser ligada sem tocar no restante do app.
abstract class AppDatabase {
  /// Cria as tabelas (se nao existirem) e semeia o usuario padrao.
  Future<void> initialize();

  /// SELECT generico. Retorna linhas como mapas coluna -> valor.
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> arguments = const [],
  ]);

  /// INSERT generico. Retorna o id da linha criada.
  Future<int> insert(String sql, [List<Object?> arguments = const []]);

  /// UPDATE ou DELETE generico.
  Future<void> execute(String sql, [List<Object?> arguments = const []]);

  Future<void> close();
}
