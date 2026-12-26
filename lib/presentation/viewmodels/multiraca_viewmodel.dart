import 'package:flutter/foundation.dart';

import '../../data/services/cruzamento_service.dart';
import '../../domain/entities/perfil_raca.dart';
import '../../domain/entities/previsao_cruzamento.dart';
import '../../domain/entities/raca_animal.dart';
import '../../domain/repositories/raca_repository.dart';

/// ViewModel da tela Multiraca: racas arrastaveis (pai/mae) separadas
/// por especie (cachorros ou coelhos) e a previsao do cruzamento,
/// calculada pelo [CruzamentoService].
class MultiracaViewModel extends ChangeNotifier {
  MultiracaViewModel(this._repository);

  final RacaRepository _repository;

  List<RacaAnimal> _racas = const [];
  Map<String, PerfilRaca> _perfis = const {};
  EspecieAnimal _especie = EspecieAnimal.cachorro;
  RacaAnimal? _pai;
  RacaAnimal? _mae;
  bool _isLoading = false;

  List<RacaAnimal> get racas => _racas;
  EspecieAnimal get especie => _especie;
  RacaAnimal? get pai => _pai;
  RacaAnimal? get mae => _mae;
  bool get isLoading => _isLoading;
  bool get temAmbos => _pai != null && _mae != null;

  PrevisaoCruzamento? get previsao {
    final pai = _pai;
    final mae = _mae;
    if (pai == null || mae == null) return null;
    return CruzamentoService.prever(
      pai,
      mae,
      perfilPai: _perfis[pai.id],
      perfilMae: _perfis[mae.id],
    );
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    // Lista apenas da especie ativa: impossivel misturar especies.
    _racas = await _repository.getAll(especie: _especie);
    _perfis = await _repository.getPerfis();
    _isLoading = false;
    notifyListeners();
  }

  /// Troca a especie ativa (Cachorro/Coelho), limpando pai e mae
  /// para nunca misturar especies num cruzamento.
  Future<void> definirEspecie(EspecieAnimal especie) async {
    if (_especie == especie) return;
    _especie = especie;
    _pai = null;
    _mae = null;
    notifyListeners();
    await load();
  }

  void definirPai(RacaAnimal raca) {
    if (raca.especie != _especie) return;
    _pai = raca;
    notifyListeners();
  }

  void definirMae(RacaAnimal raca) {
    if (raca.especie != _especie) return;
    _mae = raca;
    notifyListeners();
  }

  void removerPai() {
    _pai = null;
    notifyListeners();
  }

  void removerMae() {
    _mae = null;
    notifyListeners();
  }

  void limpar() {
    _pai = null;
    _mae = null;
    notifyListeners();
  }
}
