import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/data/datasources/raca_datasource_impl.dart';
import 'package:veterinario/data/repositories/raca_repository_impl.dart';
import 'package:veterinario/domain/entities/raca_animal.dart';
import 'package:veterinario/presentation/viewmodels/catalogo_viewmodel.dart';

void main() {
  final repository = RacaRepositoryImpl(RacaDatasourceImpl());

  test('catalogo de caes e coelhos, com foto e caracteristicas', () async {
    final todas = await repository.getAll();
    expect(todas.length, 68);
    expect(todas.where((r) => r.especie == EspecieAnimal.cachorro).length, 36);
    expect(todas.where((r) => r.especie == EspecieAnimal.coelho).length, 32);
    for (final raca in todas) {
      expect(raca.imagem, startsWith('assets/racas/'));
      expect(raca.porte, isNotEmpty);
      expect(raca.caracteristicasOk, isTrue);
    }
  });

  test('filtro por especie (gatos ainda nao) e busca por nome', () async {
    final gatos = await repository.getAll(especie: EspecieAnimal.gato);
    expect(gatos, isEmpty);

    final caes = await repository.getAll(especie: EspecieAnimal.cachorro);
    expect(caes.length, 36);

    final coelhos = await repository.getAll(especie: EspecieAnimal.coelho);
    expect(coelhos.length, 32);
    expect(coelhos.every((r) => r.especie == EspecieAnimal.coelho), isTrue);
    final gigante = await repository.getById('gigante-flamengo');
    expect(gigante!.especie, EspecieAnimal.coelho);
    expect(gigante.faixaPeso, '6 a 8 kg');

    final busca = await repository.getAll(busca: 'labrador');
    expect(busca.single.nome, 'Labrador Retriever');

    final poodle = await repository.getById('poodle');
    expect(poodle!.especie, EspecieAnimal.cachorro);
    expect(poodle.faixaPeso, '20 a 32 kg');
    expect(await repository.getById('siames'), isNull);
  });

  test('ViewModel filtra especie e busca', () async {
    final vm = CatalogoViewModel(
      repository,
      especieInicial: EspecieAnimal.cachorro,
    );
    await vm.load();
    expect(vm.racas.length, 36);

    await vm.filtrarEspecie(EspecieAnimal.gato);
    expect(vm.racas.length, 0);

    await vm.filtrarEspecie(null);
    await vm.buscar('golden');
    expect(vm.racas.single.nome, 'Golden Retriever');

    final vmCoelhos = CatalogoViewModel(
      repository,
      especieInicial: EspecieAnimal.coelho,
    );
    await vmCoelhos.load();
    expect(vmCoelhos.racas.length, 32);
    expect(
      vmCoelhos.racas.every((r) => r.especie == EspecieAnimal.coelho),
      isTrue,
    );
  });
}

extension on RacaAnimal {
  bool get caracteristicasOk =>
      alturaMedia.isNotEmpty &&
      expectativaVida.isNotEmpty &&
      temperamento.isNotEmpty &&
      cuidados.isNotEmpty &&
      canilNome.isNotEmpty;
}
