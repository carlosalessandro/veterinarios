/// Cliente da clinica veterinaria (dono do pet). Entidade pura de dominio:
/// nao conhece SQLite, PostgreSQL nem widgets. Apenas sabe converter-se
/// para/de mapa de linha de banco (toMap/fromMap).
class Cliente {
  const Cliente({
    this.id,
    required this.nome,
    required this.telefone,
    required this.email,
    this.cpf = '',
    this.endereco = '',
  });

  final int? id;
  final String nome;
  final String telefone;
  final String email;
  final String cpf;
  final String endereco;

  bool get isNew => id == null;

  Cliente copyWith({
    int? id,
    String? nome,
    String? telefone,
    String? email,
    String? cpf,
    String? endereco,
  }) {
    return Cliente(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      email: email ?? this.email,
      cpf: cpf ?? this.cpf,
      endereco: endereco ?? this.endereco,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'nome': nome,
    'telefone': telefone,
    'email': email,
    'cpf': cpf,
    'endereco': endereco,
  };

  factory Cliente.fromMap(Map<String, Object?> map) => Cliente(
    id: (map['id'] as num?)?.toInt(),
    nome: map['nome'] as String? ?? '',
    telefone: map['telefone'] as String? ?? '',
    email: map['email'] as String? ?? '',
    cpf: map['cpf'] as String? ?? '',
    endereco: map['endereco'] as String? ?? '',
  );
}
