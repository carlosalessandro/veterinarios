import '../../domain/entities/agendamento.dart';
import '../../domain/repositories/agendamento_repository.dart';
import '../datasources/agendamento_datasource.dart';

/// Regras de negocio de agendamentos + delegacao ao datasource.
class AgendamentoRepositoryImpl implements AgendamentoRepository {
  AgendamentoRepositoryImpl(this._datasource);

  final AgendamentoDatasource _datasource;

  @override
  Future<List<Agendamento>> getAll() => _datasource.fetchAll();

  @override
  Future<Agendamento> save(Agendamento agendamento) async {
    final normalized = agendamento.copyWith(
      pet: agendamento.pet.trim(),
      observacoes: agendamento.observacoes.trim(),
    );
    if (normalized.isNew) {
      final id = await _datasource.insert(normalized);
      return normalized.copyWith(id: id);
    }
    await _datasource.update(normalized);
    return normalized;
  }

  @override
  Future<void> updateStatus(int id, AgendamentoStatus status) =>
      _datasource.updateStatus(id, status);

  @override
  Future<void> delete(int id) => _datasource.delete(id);
}
