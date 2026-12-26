import '../entities/perfil_raca.dart';
import '../entities/raca_animal.dart';

/// Contrato do catalogo de especies/racas.
abstract class RacaRepository {
  Future<List<RacaAnimal>> getAll({EspecieAnimal? especie, String busca = ''});
  Future<RacaAnimal?> getById(String id);

  /// Perfis comportamentais por id (para a tela Multiraca).
  Future<Map<String, PerfilRaca>> getPerfis();
}
