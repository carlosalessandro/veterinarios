import '../entities/comprovante.dart';

/// Contrato de acesso a comprovantes/recibos.
abstract class ComprovanteRepository {
  /// Todos os recibos, do mais recente para o mais antigo.
  Future<List<Comprovante>> getAll({int? clienteId});

  /// Insere (id null) ou atualiza (id preenchido). Retorna a entidade salva.
  Future<Comprovante> save(Comprovante comprovante);

  Future<void> delete(int id);
}
