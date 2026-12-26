import 'package:flutter/material.dart';

import '../../../domain/entities/agendamento.dart';

/// Etiqueta colorida com a situacao da visita (usada na lista e no painel).
class AgendamentoStatusChip extends StatelessWidget {
  const AgendamentoStatusChip({super.key, required this.status});

  final AgendamentoStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      AgendamentoStatus.agendado => Colors.orange,
      AgendamentoStatus.confirmado => Colors.blue,
      AgendamentoStatus.concluido => Colors.green,
      AgendamentoStatus.cancelado => Colors.red,
    };
    return Chip(
      label: Text(status.label),
      side: BorderSide(color: color),
      labelStyle: TextStyle(color: color, fontSize: 11),
      visualDensity: VisualDensity.compact,
    );
  }
}
