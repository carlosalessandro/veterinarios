import '../entities/agendamento.dart';

/// Contrato de acesso a agendamentos/visitas.
abstract class AgendamentoRepository {
  Future<List<Agendamento>> getAll();

  /// Insere (id null) ou atualiza (id preenchido). Retorna a entidade salva.
  Future<Agendamento> save(Agendamento agendamento);

  Future<void> updateStatus(int id, AgendamentoStatus status);
  Future<void> delete(int id);
}
