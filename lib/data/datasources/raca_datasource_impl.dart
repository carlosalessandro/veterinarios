import '../../domain/entities/perfil_raca.dart';
import '../../domain/entities/raca_animal.dart';
import '../catalogo/perfis_coelhos.dart';
import '../catalogo/perfis_racas.dart';
import '../catalogo/racas_catalogo.dart';
import 'raca_datasource.dart';

/// Catalogo em memoria ([racasCatalogo]) com filtros por especie/busca.
class RacaDatasourceImpl implements RacaDatasource {
  @override
  Future<List<RacaAnimal>> fetchAll({
    EspecieAnimal? especie,
    String busca = '',
  }) async {
    final termo = busca.trim().toLowerCase();
    return racasCatalogo.where((raca) {
      final okEspecie = especie == null || raca.especie == especie;
      final okBusca =
          termo.isEmpty ||
          raca.nome.toLowerCase().contains(termo) ||
          raca.temperamento.toLowerCase().contains(termo) ||
          raca.origem.toLowerCase().contains(termo);
      return okEspecie && okBusca;
    }).toList();
  }

  @override
  Future<Map<String, PerfilRaca>> fetchPerfis() async => {
    ...perfisRacas,
    ...perfisCoelhos,
  };

  @override
  Future<RacaAnimal?> fetchById(String id) async {
    for (final raca in racasCatalogo) {
      if (raca.id == id) return raca;
    }
    return null;
  }
}
