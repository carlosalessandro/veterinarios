import '../../domain/entities/comprovante.dart';

/// Fonte de dados de comprovantes (SQL).
abstract class ComprovanteDatasource {
  Future<List<Comprovante>> fetchAll({int? clienteId});
  Future<int> insert(Comprovante comprovante);
  Future<void> update(Comprovante comprovante);
  Future<void> delete(int id);
}
