import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/data/catalogo/perfis_coelhos.dart';
import 'package:veterinario/data/catalogo/perfis_racas.dart';
import 'package:veterinario/data/catalogo/racas_catalogo.dart';
import 'package:veterinario/data/datasources/raca_datasource_impl.dart';
import 'package:veterinario/data/repositories/raca_repository_impl.dart';
import 'package:veterinario/data/services/cruzamento_service.dart';
import 'package:veterinario/domain/entities/raca_animal.dart';
import 'package:veterinario/presentation/viewmodels/multiraca_viewmodel.dart';

void main() {
  group('CruzamentoService', () {
    test('labrador x poodle vira Labradoodle, ordem nao importa', () {
      final labrador = racasCatalogo.firstWhere((r) => r.id == 'labrador');
      final poodle = racasCatalogo.firstWhere((r) => r.id == 'poodle');

      final previsao = CruzamentoService.prever(labrador, poodle);
      expect(previsao.nomeSugerido, 'Labradoodle');
      expect(previsao.ehRacaPura, isFalse);
      // Media dos pesos: (25+20)/2=22,5 e (36+32)/2=34.
      expect(previsao.pesoMinKg, 22.5);
      expect(previsao.pesoMaxKg, 34);
      expect(previsao.faixaPeso, '22,5 a 34 kg');

      final invertido = CruzamentoService.prever(poodle, labrador);
      expect(invertido.nomeSugerido, 'Labradoodle');
    });

    test('mesma raca nos dois lados = filhote de raca pura', () {
      final beagle = racasCatalogo.firstWhere((r) => r.id == 'beagle');
      final previsao = CruzamentoService.prever(beagle, beagle);
      expect(previsao.ehRacaPura, isTrue);
      expect(previsao.nomeSugerido, beagle.nome);
      expect(previsao.pesoMinKg, beagle.pesoMinKg);
    });

    test('cruzamento sem nome comercial usa os nomes dos pais', () {
      final previsao = CruzamentoService.prever(
        racasCatalogo.firstWhere((r) => r.id == 'akita'),
        racasCatalogo.firstWhere((r) => r.id == 'shiba'),
      );
      expect(previsao.nomeSugerido, contains('Akita'));
      expect(previsao.nomeSugerido, contains('Shiba'));
    });

    test('avisos: braquicefalicos e diferenca grande de porte', () {
      final pug = racasCatalogo.firstWhere((r) => r.id == 'pug');
      final bulldog = racasCatalogo.firstWhere(
        (r) => r.id == 'bulldog-frances',
      );
      final braqui = CruzamentoService.prever(pug, bulldog);
      expect(braqui.avisos.any((a) => a.contains('braquicefalico')), isTrue);

      final dogue = racasCatalogo.firstWhere((r) => r.id == 'dogue-alemao');
      final chihuahua = racasCatalogo.firstWhere((r) => r.id == 'chihuahua');
      final dispar = CruzamentoService.prever(chihuahua, dogue);
      expect(
        dispar.avisos.any((a) => a.contains('Diferenca grande de porte')),
        isTrue,
      );
    });

    test('personalidade: escores do pai, da mae e faixa do filhote', () {
      final labrador = racasCatalogo.firstWhere((r) => r.id == 'labrador');
      final golden = racasCatalogo.firstWhere((r) => r.id == 'golden');
      final previsao = CruzamentoService.prever(
        labrador,
        golden,
        perfilPai: perfisRacas['labrador'],
        perfilMae: perfisRacas['golden'],
      );

      final sociabilidade = previsao.personalidade.firstWhere(
        (t) => t.nome == 'Sociabilidade',
      );
      expect(sociabilidade.pai, 92);
      expect(sociabilidade.mae, 95);
      expect(sociabilidade.filhoEsperado, 93.5);
      expect(sociabilidade.faixaMin, lessThanOrEqualTo(93));
      expect(sociabilidade.faixaMax, greaterThanOrEqualTo(94));
      // Energia tambem e um traco previsto.
      expect(previsao.personalidade.any((t) => t.nome == 'Energia'), isTrue);
    });

    test('distribuicoes de porte e pelagem somam 100%', () {
      final labrador = racasCatalogo.firstWhere((r) => r.id == 'labrador');
      final golden = racasCatalogo.firstWhere((r) => r.id == 'golden');
      final previsao = CruzamentoService.prever(
        labrador,
        golden,
        perfilPai: perfisRacas['labrador'],
        perfilMae: perfisRacas['golden'],
      );

      final somaPorte = previsao.porteProbabilidades.values.fold<double>(
        0,
        (s, v) => s + v,
      );
      expect(somaPorte, closeTo(1, 0.001));
      expect(previsao.porteMaisProvavel, 'Grande');

      // Labrador curto x Golden longo: 37,5/25/37,5 apos suavizacao+bordas.
      expect(previsao.pelagemProbabilidades['Curta'], closeTo(0.375, 0.01));
      expect(previsao.pelagemProbabilidades['Média'], closeTo(0.25, 0.01));
      expect(previsao.pelagemProbabilidades['Longa'], closeTo(0.375, 0.01));
    });

    test('cores provaveis e riscos de saude combinados', () {
      final labrador = racasCatalogo.firstWhere((r) => r.id == 'labrador');
      final golden = racasCatalogo.firstWhere((r) => r.id == 'golden');
      final previsao = CruzamentoService.prever(
        labrador,
        golden,
        perfilPai: perfisRacas['labrador'],
        perfilMae: perfisRacas['golden'],
      );

      // Displasia nos dois pais = Alto; obesidade so no pai = Moderado.
      final displasia = previsao.riscosSaude.firstWhere(
        (r) => r.condicao.contains('Displasia de quadril'),
      );
      expect(displasia.nivel, 'Alto');
      final obesidade = previsao.riscosSaude.firstWhere(
        (r) => r.condicao == 'Obesidade',
      );
      expect(obesidade.nivel, 'Moderado');

      // Peso provavel P10-P90 em volta da media dos pais (~29,75 kg).
      expect(previsao.pesoP10Kg, lessThan(29.75));
      expect(previsao.pesoP90Kg, greaterThan(29.75));
    });

    test('cruzamento entre especies diferentes e recusado', () {
      final labrador = racasCatalogo.firstWhere((r) => r.id == 'labrador');
      final miniRex = racasCatalogo.firstWhere((r) => r.id == 'mini-rex');
      expect(
        () => CruzamentoService.prever(labrador, miniRex),
        throwsArgumentError,
      );
    });

    test('coelhos: personalidade e pelagem previstas dos dois pais', () {
      final miniRex = racasCatalogo.firstWhere((r) => r.id == 'mini-rex');
      final lionhead = racasCatalogo.firstWhere(
        (r) => r.id == 'cabeca-de-leao',
      );
      final previsao = CruzamentoService.prever(
        miniRex,
        lionhead,
        perfilPai: perfisCoelhos['mini-rex'],
        perfilMae: perfisCoelhos['cabeca-de-leao'],
      );

      final sociabilidade = previsao.personalidade.firstWhere(
        (t) => t.nome == 'Sociabilidade',
      );
      expect(sociabilidade.filhoEsperado, 86.5);
      // Mini Rex = pelagem curta, Cabeca de Leao = longa (juba).
      expect(previsao.pelagemProbabilidades['Curta'], closeTo(0.375, 0.01));
      expect(previsao.pelagemProbabilidades['Longa'], closeTo(0.375, 0.01));
      final somaPorte = previsao.porteProbabilidades.values.fold<double>(
        0,
        (s, v) => s + v,
      );
      expect(somaPorte, closeTo(1, 0.001));
      // Altura de coelho traz comprimento + orelhas: vale o comprimento.
      expect(previsao.alturaMediaTexto, contains('cm'));
      expect(previsao.alturaMediaTexto, isNot(contains(' - ')));
    });

    test('tracos comuns de temperamento sao combinados', () {
      final previsao = CruzamentoService.prever(
        racasCatalogo.firstWhere((r) => r.id == 'labrador'),
        racasCatalogo.firstWhere((r) => r.id == 'golden'),
      );
      expect(previsao.tracosComuns, contains('Docil'));
      expect(previsao.tracosComuns, contains('Ativo'));
    });
  });

  test('MultiracaViewModel define pai/mae e limpa', () async {
    final vm = MultiracaViewModel(RacaRepositoryImpl(RacaDatasourceImpl()));
    await vm.load();
    expect(vm.racas.length, 36);
    expect(vm.previsao, isNull);

    final pug = racasCatalogo.firstWhere((r) => r.id == 'pug');
    final beagle = racasCatalogo.firstWhere((r) => r.id == 'beagle');
    vm.definirPai(beagle);
    expect(vm.previsao, isNull); // falta a mae

    vm.definirMae(pug);
    expect(vm.previsao?.nomeSugerido, 'Puggle');

    vm.removerMae();
    expect(vm.previsao, isNull);

    vm.definirMae(pug);
    vm.limpar();
    expect(vm.pai, isNull);
    expect(vm.mae, isNull);

    // Trocar de especie limpa o casal e recarrega so daquela especie.
    vm.definirPai(beagle);
    await vm.definirEspecie(EspecieAnimal.coelho);
    expect(vm.pai, isNull);
    expect(vm.racas.length, 32);
    expect(vm.racas.every((r) => r.especie == EspecieAnimal.coelho), isTrue);

    // Raca de outra especie e ignorada nos campos.
    vm.definirPai(beagle);
    expect(vm.pai, isNull);
    final miniRex = racasCatalogo.firstWhere((r) => r.id == 'mini-rex');
    final lionhead = racasCatalogo.firstWhere((r) => r.id == 'cabeca-de-leao');
    vm.definirPai(miniRex);
    vm.definirMae(lionhead);
    expect(vm.previsao, isNotNull);
    expect(vm.previsao!.nomeSugerido, contains('Mini Rex'));
  });
}
