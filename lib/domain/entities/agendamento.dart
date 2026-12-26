/// Situacao de uma visita agendada.
enum AgendamentoStatus {
  agendado('Agendado'),
  confirmado('Confirmado'),
  concluido('Concluido'),
  cancelado('Cancelado');

  const AgendamentoStatus(this.label);
  final String label;

  static AgendamentoStatus fromName(String? name) =>
      AgendamentoStatus.values.firstWhere(
        (s) => s.name == name,
        orElse: () => AgendamentoStatus.agendado,
      );
}

/// Visita de um pet: liga um [cliente] a um [funcionario] em data/hora.
class Agendamento {
  const Agendamento({
    this.id,
    required this.clienteId,
    required this.funcionarioId,
    required this.pet,
    required this.servico,
    required this.dataHora,
    this.status = AgendamentoStatus.agendado,
    this.observacoes = '',
  });

  /// Servicos oferecidos no agendamento.
  static const List<String> servicos = [
    'Consulta',
    'Vacina',
    'Banho e Tosa',
    'Cirurgia',
    'Exame',
    'Retorno',
  ];

  final int? id;
  final int clienteId;
  final int funcionarioId;
  final String pet;
  final String servico;
  final DateTime dataHora;
  final AgendamentoStatus status;
  final String observacoes;

  bool get isNew => id == null;

  Agendamento copyWith({
    int? id,
    int? clienteId,
    int? funcionarioId,
    String? pet,
    String? servico,
    DateTime? dataHora,
    AgendamentoStatus? status,
    String? observacoes,
  }) {
    return Agendamento(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      funcionarioId: funcionarioId ?? this.funcionarioId,
      pet: pet ?? this.pet,
      servico: servico ?? this.servico,
      dataHora: dataHora ?? this.dataHora,
      status: status ?? this.status,
      observacoes: observacoes ?? this.observacoes,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'cliente_id': clienteId,
    'funcionario_id': funcionarioId,
    'pet': pet,
    'servico': servico,
    // ISO8601 em texto: funciona igual no SQLite e no PostgreSQL.
    'data_hora': dataHora.toIso8601String(),
    'status': status.name,
    'observacoes': observacoes,
  };

  factory Agendamento.fromMap(Map<String, Object?> map) => Agendamento(
    id: (map['id'] as num?)?.toInt(),
    clienteId: (map['cliente_id'] as num?)?.toInt() ?? 0,
    funcionarioId: (map['funcionario_id'] as num?)?.toInt() ?? 0,
    pet: map['pet'] as String? ?? '',
    servico: map['servico'] as String? ?? '',
    dataHora:
        DateTime.tryParse(map['data_hora'] as String? ?? '') ?? DateTime.now(),
    status: AgendamentoStatus.fromName(map['status'] as String?),
    observacoes: map['observacoes'] as String? ?? '',
  );
}
