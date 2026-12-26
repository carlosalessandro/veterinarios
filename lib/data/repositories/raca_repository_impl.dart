import '../../domain/entities/perfil_raca.dart';
import '../../domain/entities/raca_animal.dart';
import '../../domain/repositories/raca_repository.dart';
import '../datasources/raca_datasource.dart';

/// Delega ao datasource do catalogo (estatico).
class RacaRepositoryImpl implements RacaRepository {
  RacaRepositoryImpl(this._datasource);

  final RacaDatasource _datasource;

  @override
  Future<List<RacaAnimal>> getAll({
    EspecieAnimal? especie,
    String busca = '',
  }) => _datasource.fetchAll(especie: especie, busca: busca);

  @override
  Future<RacaAnimal?> getById(String id) => _datasource.fetchById(id);

  @override
  Future<Map<String, PerfilRaca>> getPerfis() => _datasource.fetchPerfis();
}
