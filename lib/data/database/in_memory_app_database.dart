import '../../core/database/app_database.dart';

/// Banco em MEMORIA, usado apenas no desenvolvimento web (Edge/Chrome).
///
/// Motivo: navegador nao tem acesso a `dart:io` (Platform, arquivos,
/// sockets TCP), entao nem o SQLite local nem o PostgreSQL direto
/// funcionam na web. Este banco guarda as tabelas em mapas na memoria
/// da pagina e entende exatamente o SQL gerado pelos datasources
/// (SELECT com WHERE/LIKE/ORDER BY/LIMIT, INSERT, UPDATE e DELETE
/// simples). Os dados se perdem ao recarregar a pagina — e um banco
/// de demonstracao/desenvolvimento, nao de producao.
class InMemoryAppDatabase implements AppDatabase {
  final Map<String, List<Map<String, Object?>>> _tables = {
    'clientes': [],
    'funcionarios': [],
    'agendamentos': [],
    'comprovantes': [],
  };
  final Map<String, int> _nextId = {
    'clientes': 1,
    'funcionarios': 1,
    'agendamentos': 1,
    'comprovantes': 1,
  };

  @override
  Future<void> initialize() async {
    if (_tables['funcionarios']!.isNotEmpty) return;
    _seed('funcionarios', {
      'nome': 'Administrador',
      'cargo': 'Administrador',
      'telefone': '(00) 00000-0000',
      'email': 'admin@veterinario.com',
      'usuario': 'admin',
      'senha': 'admin123',
      'ativo': 1,
    });
    _seed('funcionarios', {
      'nome': 'Dra. Maria Silva',
      'cargo': 'Veterinario',
      'telefone': '(11) 98888-0001',
      'email': 'maria@veterinario.com',
      'usuario': 'maria',
      'senha': '123456',
      'ativo': 1,
    });
    _seed('clientes', {
      'nome': 'Joao Pereira',
      'telefone': '(11) 97777-0002',
      'email': 'joao.pereira@email.com',
      'cpf': '',
      'endereco': 'Rua das Flores, 123',
    });
  }

  int _seed(String table, Map<String, Object?> values) {
    final id = _nextId[table]!;
    _nextId[table] = id + 1;
    _tables[table]!.add({'id': id, ...values});
    return id;
  }

  List<Map<String, Object?>> _table(String name) {
    final table = _tables[name];
    if (table == null) throw UnsupportedError('Tabela desconhecida: $name');
    return table;
  }

  @override
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> arguments = const [],
  ]) async {
    final normalized = sql.replaceAll(RegExp(r'\s+'), ' ').trim();

    final countMatch = RegExp(
      r'SELECT COUNT\(\*\) FROM (\w+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (countMatch != null) {
      return [
        {'COUNT(*)': _table(countMatch.group(1)!).length},
      ];
    }

    final tableMatch = RegExp(
      r'FROM\s+(\w+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (tableMatch == null) {
      throw UnsupportedError('InMemory: SELECT nao suportado: $sql');
    }
    var rows = _table(
      tableMatch.group(1)!,
    ).map((r) => Map<String, Object?>.from(r)).toList();

    final whereMatch = RegExp(
      r'WHERE\s+(.+?)(?=\s+ORDER BY|\s+LIMIT|$)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (whereMatch != null) {
      rows = _applyWhere(rows, whereMatch.group(1)!, arguments);
    }

    final orderMatch = RegExp(
      r'ORDER BY\s+(\w+)(\s+DESC)?',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (orderMatch != null) {
      final column = orderMatch.group(1)!;
      final descending = orderMatch.group(2) != null;
      rows.sort((a, b) {
        final comparison = '${a[column]}'.compareTo('${b[column]}');
        return descending ? -comparison : comparison;
      });
    }

    final limitMatch = RegExp(
      r'LIMIT\s+(\d+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (limitMatch != null) {
      rows = rows.take(int.parse(limitMatch.group(1)!)).toList();
    }
    return rows;
  }

  List<Map<String, Object?>> _applyWhere(
    List<Map<String, Object?>> rows,
    String whereClause,
    List<Object?> arguments,
  ) {
    // Suporta condicoes ligadas por OR (usado na busca) ou uma so condicao.
    final conditions = whereClause.split(
      RegExp(r'\s+OR\s+', caseSensitive: false),
    );
    var argIndex = 0;
    final predicates = conditions.map((condition) {
      final match = RegExp(
        r'(\w+)\s+(LIKE|=)\s+\?',
        caseSensitive: false,
      ).firstMatch(condition.trim());
      if (match == null) {
        throw UnsupportedError('InMemory: condicao nao suportada: $condition');
      }
      final column = match.group(1)!;
      final isLike = match.group(2)!.toUpperCase() == 'LIKE';
      final arg = arguments[argIndex++];
      return (Map<String, Object?> row) {
        final value = row[column];
        if (value == null) return false;
        if (!isLike) return value == arg;
        final pattern = arg.toString().split('%').map(RegExp.escape).join('.*');
        return RegExp('^$pattern\$', caseSensitive: false).hasMatch('$value');
      };
    }).toList();

    return rows.where((row) => predicates.any((p) => p(row))).toList();
  }

  @override
  Future<int> insert(String sql, [List<Object?> arguments = const []]) async {
    final normalized = sql.replaceAll(RegExp(r'\s+'), ' ').trim();
    final match = RegExp(
      r'INSERT INTO\s+(\w+)\s*\(([^)]+)\)\s*VALUES\s*\(([^)]+)\)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (match == null) {
      throw UnsupportedError('InMemory: INSERT nao suportado: $sql');
    }
    final table = match.group(1)!;
    final columns = match.group(2)!.split(',').map((c) => c.trim()).toList();
    if (columns.length != arguments.length) {
      throw ArgumentError('INSERT: colunas != argumentos em: $sql');
    }
    return _seed(table, {
      for (var i = 0; i < columns.length; i++) columns[i]: arguments[i],
    });
  }

  @override
  Future<void> execute(String sql, [List<Object?> arguments = const []]) async {
    final normalized = sql.replaceAll(RegExp(r'\s+'), ' ').trim();

    final updateMatch = RegExp(
      r'UPDATE\s+(\w+)\s+SET\s+(.+?)\s+WHERE\s+id\s*=\s*\?',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (updateMatch != null) {
      final assignments = updateMatch
          .group(2)!
          .split(',')
          .map((s) => s.trim())
          .map((s) => RegExp(r'^(\w+)\s*=\s*\?$').firstMatch(s)?.group(1))
          .toList();
      final id = arguments.last;
      final row = _table(updateMatch.group(1)!).firstWhere(
        (r) => r['id'] == id,
        orElse: () => throw StateError('Registro nao encontrado: $id'),
      );
      for (var i = 0; i < assignments.length; i++) {
        row[assignments[i]!] = arguments[i];
      }
      return;
    }

    final deleteMatch = RegExp(
      r'DELETE FROM\s+(\w+)\s+WHERE\s+id\s*=\s*\?',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (deleteMatch != null) {
      _table(
        deleteMatch.group(1)!,
      ).removeWhere((r) => r['id'] == arguments.first);
      return;
    }

    throw UnsupportedError('InMemory: comando nao suportado: $sql');
  }

  @override
  Future<void> close() async {
    // Nada a fechar: os dados vivem na memoria da pagina.
  }
}
