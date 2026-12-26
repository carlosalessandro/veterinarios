import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/domain/entities/cliente.dart';
import 'package:veterinario/presentation/viewmodels/cliente_viewmodel.dart';

import 'fakes.dart';

void main() {
  test('load traz clientes e search filtra por nome', () async {
    final vm = ClienteViewModel(FakeClienteRepository());
    await vm.load();
    expect(vm.clientes.length, 2);

    await vm.search('ana');
    expect(vm.clientes.length, 1);
    expect(vm.clientes.first.nome, 'Ana Souza');
  });

  test('save insere novo cliente e recarrega a lista', () async {
    final vm = ClienteViewModel(FakeClienteRepository());
    await vm.load();

    final ok = await vm.save(
      const Cliente(
        nome: 'Carlos Lima',
        telefone: '11955550004',
        email: 'carlos@email.com',
      ),
    );

    expect(ok, isTrue);
    expect(vm.clientes.length, 3);
    expect(vm.clientes.last.id, isNotNull);
  });
}
