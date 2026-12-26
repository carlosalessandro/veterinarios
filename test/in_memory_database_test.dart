import 'package:flutter_test/flutter_test.dart';
import 'package:veterinario/data/database/in_memory_app_database.dart';
import 'package:veterinario/data/datasources/agendamento_datasource_impl.dart';
import 'package:veterinario/data/datasources/cliente_datasource_impl.dart';
import 'package:veterinario/data/datasources/comprovante_datasource_impl.dart';
import 'package:veterinario/data/datasources/funcionario_datasource_impl.dart';
import 'package:veterinario/data/repositories/agendamento_repository_impl.dart';
import 'package:veterinario/data/repositories/auth_repository_impl.dart';
import 'package:veterinario/data/repositories/cliente_repository_impl.dart';
import 'package:veterinario/data/repositories/comprovante_repository_impl.dart';
import 'package:veterinario/domain/entities/agendamento.dart';
import 'package:veterinario/domain/entities/cliente.dart';
import 'package:veterinario/domain/entities/comprovante.dart';

/// Mesmo caminho do teste SQLite, mas sobre o banco em memoria da web.
void main() {
  test('seed + CRUD cliente/agendamento + login', () async {
    final db = InMemoryAppDatabase();
    await db.initialize();

    final auth = AuthRepositoryImpl(FuncionarioDatasourceImpl(db));
    expect(await auth.login('admin', 'admin123'), isNotNull);
    expect(await auth.login('admin@veterinario.com', 'admin123'), isNotNull);
    expect(await auth.login('admin', 'errada'), isNull);

    final clienteRepo = ClienteRepositoryImpl(ClienteDatasourceImpl(db));
    final agendamentoRepo = AgendamentoRepositoryImpl(
      AgendamentoDatasourceImpl(db),
    );

    final cliente = await clienteRepo.save(
      const Cliente(
        nome: 'Cliente Teste Web',
        telefone: '11911110000',
        email: 'teste.web@email.com',
      ),
    );
    expect(cliente.id, isNotNull);

    // Busca com LIKE (WHERE nome LIKE ? OR email LIKE ?).
    final encontrados = await clienteRepo.getAll(search: 'Teste Web');
    expect(encontrados.any((c) => c.id == cliente.id), isTrue);

    // Edicao (UPDATE com varias colunas).
    final editado = await clienteRepo.save(
      cliente.copyWith(telefone: '11922220000'),
    );
    expect(editado.telefone, '11922220000');
    expect((await clienteRepo.getById(cliente.id!))!.telefone, '11922220000');

    final veterinario = await FuncionarioDatasourceImpl(
      db,
    ).fetchByEmail('maria@veterinario.com');
    final visita = await agendamentoRepo.save(
      Agendamento(
        clienteId: cliente.id!,
        funcionarioId: veterinario!.id!,
        pet: 'Rex',
        servico: 'Consulta',
        dataHora: DateTime(2027, 1, 10, 10),
      ),
    );
    expect(visita.id, isNotNull);

    await agendamentoRepo.updateStatus(visita.id!, AgendamentoStatus.concluido);
    final todas = await agendamentoRepo.getAll();
    expect(
      todas.singleWhere((a) => a.id == visita.id).status,
      AgendamentoStatus.concluido,
    );

    // Comprovante (recibo) do servico realizado.
    final comprovanteRepo = ComprovanteRepositoryImpl(
      ComprovanteDatasourceImpl(db),
    );
    final recibo = await comprovanteRepo.save(
      Comprovante(
        clienteId: cliente.id!,
        funcionarioId: veterinario.id,
        agendamentoId: visita.id,
        pet: 'Rex',
        servico: 'Consulta',
        valor: 180.5,
        formaPagamento: FormaPagamento.pix,
        dataPagamento: DateTime(2027, 1, 10, 11),
      ),
    );
    expect(recibo.id, isNotNull);
    expect(
      (await comprovanteRepo.getAll(clienteId: cliente.id!)).single.valor,
      180.5,
    );
    await comprovanteRepo.delete(recibo.id!);

    await agendamentoRepo.delete(visita.id!);
    await clienteRepo.delete(cliente.id!);
    expect(await clienteRepo.getAll(search: 'Teste Web'), isEmpty);

    await db.close();
  });
}
