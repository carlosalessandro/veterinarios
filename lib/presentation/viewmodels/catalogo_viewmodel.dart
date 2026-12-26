import 'package:flutter/foundation.dart';

import '../../domain/entities/raca_animal.dart';
import '../../domain/repositories/raca_repository.dart';

/// ViewModel do catalogo: filtro por especie + busca por nome.
class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repository, {EspecieAnimal? especieInicial})
    : _especie = especieInicial;

  final RacaRepository _repository;

  List<RacaAnimal> _racas = const [];
  EspecieAnimal? _especie;
  String _busca = '';
  bool _isLoading = false;

  List<RacaAnimal> get racas => _racas;
  EspecieAnimal? get especie => _especie;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _racas = await _repository.getAll(especie: _especie, busca: _busca);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> buscar(String termo) async {
    _busca = termo;
    await load();
  }

  Future<void> filtrarEspecie(EspecieAnimal? especie) async {
    _especie = especie;
    await load();
  }
}
