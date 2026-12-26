import '../entities/cliente.dart';

/// Contrato de acesso a clientes. Quem chama (ViewModel) nao sabe
/// se os dados vem do SQLite, do PostgreSQL ou de uma API REST.
abstract class ClienteRepository {
  Future<List<Cliente>> getAll({String search = ''});
  Future<Cliente?> getById(int id);

  /// Insere (id null) ou atualiza (id preenchido). Retorna a entidade salva.
  Future<Cliente> save(Cliente cliente);

  Future<void> delete(int id);
}
