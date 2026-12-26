/// Funcionario da clinica (veterinario, atendente etc.).
/// E tambem o usuario que faz login no app.
class Funcionario {
  const Funcionario({
    this.id,
    required this.nome,
    required this.cargo,
    required this.telefone,
    required this.email,
    required this.senha,
    this.usuario = '',
    this.ativo = true,
  });

  /// Cargos oferecidos no cadastro.
  static const List<String> cargos = [
    'Administrador',
    'Veterinario',
    'Atendente',
    'Auxiliar',
    'Banho e Tosa',
  ];

  final int? id;
  final String nome;
  final String cargo;
  final String telefone;
  final String email;

  /// Nome de usuario do login (ex.: `admin`). Diferente do e-mail:
  /// e o identificador digitado na tela de login.
  final String usuario;
  final String senha;
  final bool ativo;

  bool get isNew => id == null;

  Funcionario copyWith({
    int? id,
    String? nome,
    String? cargo,
    String? telefone,
    String? email,
    String? usuario,
    String? senha,
    bool? ativo,
  }) {
    return Funcionario(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      cargo: cargo ?? this.cargo,
      telefone: telefone ?? this.telefone,
      email: email ?? this.email,
      usuario: usuario ?? this.usuario,
      senha: senha ?? this.senha,
      ativo: ativo ?? this.ativo,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'nome': nome,
    'cargo': cargo,
    'telefone': telefone,
    'email': email,
    'usuario': usuario,
    'senha': senha,
    // Banco guarda 0/1 (SQLite e o schema PostgreSQL deste app usam INTEGER).
    'ativo': ativo ? 1 : 0,
  };

  factory Funcionario.fromMap(Map<String, Object?> map) {
    final email = map['email'] as String? ?? '';
    final usuarioSalvo = (map['usuario'] as String? ?? '').trim();
    return Funcionario(
      id: (map['id'] as num?)?.toInt(),
      nome: map['nome'] as String? ?? '',
      cargo: map['cargo'] as String? ?? '',
      telefone: map['telefone'] as String? ?? '',
      email: email,
      // Bancos antigos (sem coluna usuario): usa a parte antes do @.
      usuario: usuarioSalvo.isNotEmpty ? usuarioSalvo : email.split('@').first,
      senha: map['senha'] as String? ?? '',
      ativo: _toBool(map['ativo']),
    );
  }

  static bool _toBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return true;
  }
}
