import '../../domain/entities/comprovante.dart';
import '../../domain/repositories/comprovante_repository.dart';
import '../datasources/comprovante_datasource.dart';

/// Regras de negocio de comprovantes + delegacao ao datasource.
class ComprovanteRepositoryImpl implements ComprovanteRepository {
  ComprovanteRepositoryImpl(this._datasource);

  final ComprovanteDatasource _datasource;

  @override
  Future<List<Comprovante>> getAll({int? clienteId}) =>
      _datasource.fetchAll(clienteId: clienteId);

  @override
  Future<Comprovante> save(Comprovante comprovante) async {
    final normalized = comprovante.copyWith(
      pet: comprovante.pet.trim(),
      servico: comprovante.servico.trim(),
      observacoes: comprovante.observacoes.trim(),
    );
    if (normalized.isNew) {
      final id = await _datasource.insert(normalized);
      return normalized.copyWith(id: id);
    }
    await _datasource.update(normalized);
    return normalized;
  }

  @override
  Future<void> delete(int id) => _datasource.delete(id);
}
