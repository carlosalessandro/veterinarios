/// Forma de pagamento registrada no recibo.
enum FormaPagamento {
  pix('Pix'),
  dinheiro('Dinheiro'),
  cartaoCredito('Cartao de credito'),
  cartaoDebito('Cartao de debito'),
  boleto('Boleto');

  const FormaPagamento(this.label);
  final String label;

  static FormaPagamento fromName(String? name) => FormaPagamento.values
      .firstWhere((f) => f.name == name, orElse: () => FormaPagamento.pix);
}

/// Comprovante/recibo de pagamento de um servico prestado a um cliente.
/// Pode nascer de um [Agendamento] (servico realizado) ou ser lancado
/// manualmente na tela de comprovantes.
class Comprovante {
  const Comprovante({
    this.id,
    required this.clienteId,
    this.funcionarioId,
    this.agendamentoId,
    this.pet = '',
    required this.servico,
    required this.valor,
    required this.formaPagamento,
    required this.dataPagamento,
    this.observacoes = '',
  });

  final int? id;
  final int clienteId;
  final int? funcionarioId;
  final int? agendamentoId;
  final String pet;
  final String servico;
  final double valor;
  final FormaPagamento formaPagamento;
  final DateTime dataPagamento;
  final String observacoes;

  bool get isNew => id == null;

  Comprovante copyWith({
    int? id,
    int? clienteId,
    int? funcionarioId,
    int? agendamentoId,
    String? pet,
    String? servico,
    double? valor,
    FormaPagamento? formaPagamento,
    DateTime? dataPagamento,
    String? observacoes,
  }) {
    return Comprovante(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      funcionarioId: funcionarioId ?? this.funcionarioId,
      agendamentoId: agendamentoId ?? this.agendamentoId,
      pet: pet ?? this.pet,
      servico: servico ?? this.servico,
      valor: valor ?? this.valor,
      formaPagamento: formaPagamento ?? this.formaPagamento,
      dataPagamento: dataPagamento ?? this.dataPagamento,
      observacoes: observacoes ?? this.observacoes,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'cliente_id': clienteId,
    'funcionario_id': funcionarioId,
    'agendamento_id': agendamentoId,
    'pet': pet,
    'servico': servico,
    'valor': valor,
    'forma_pagamento': formaPagamento.name,
    // ISO8601 em texto: igual no SQLite e no PostgreSQL.
    'data_pagamento': dataPagamento.toIso8601String(),
    'observacoes': observacoes,
  };

  factory Comprovante.fromMap(Map<String, Object?> map) => Comprovante(
    id: (map['id'] as num?)?.toInt(),
    clienteId: (map['cliente_id'] as num?)?.toInt() ?? 0,
    funcionarioId: (map['funcionario_id'] as num?)?.toInt(),
    agendamentoId: (map['agendamento_id'] as num?)?.toInt(),
    pet: map['pet'] as String? ?? '',
    servico: map['servico'] as String? ?? '',
    valor: (map['valor'] as num?)?.toDouble() ?? 0,
    formaPagamento: FormaPagamento.fromName(map['forma_pagamento'] as String?),
    dataPagamento:
        DateTime.tryParse(map['data_pagamento'] as String? ?? '') ??
        DateTime.now(),
    observacoes: map['observacoes'] as String? ?? '',
  );
}
