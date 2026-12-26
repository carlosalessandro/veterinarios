import '../../domain/entities/agendamento.dart';

/// Fonte de dados de agendamentos (SQL).
abstract class AgendamentoDatasource {
  Future<List<Agendamento>> fetchAll();
  Future<int> insert(Agendamento agendamento);
  Future<void> update(Agendamento agendamento);
  Future<void> updateStatus(int id, AgendamentoStatus status);
  Future<void> delete(int id);
}
