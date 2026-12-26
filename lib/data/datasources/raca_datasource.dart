import '../../domain/entities/perfil_raca.dart';
import '../../domain/entities/raca_animal.dart';

/// Fonte de dados do catalogo de racas (estatico por enquanto;
/// pode virar banco/API sem mudar o restante do app).
abstract class RacaDatasource {
  Future<List<RacaAnimal>> fetchAll({
    EspecieAnimal? especie,
    String busca = '',
  });
  Future<RacaAnimal?> fetchById(String id);

  /// Perfis comportamentais por id de raca (para cruzamentos).
  Future<Map<String, PerfilRaca>> fetchPerfis();
}
