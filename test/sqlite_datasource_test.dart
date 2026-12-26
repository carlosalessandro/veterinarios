import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:veterinario/data/database/sqlite_app_database.dart';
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

/// Integracao real: sobe o SQLite (mesmo codigo do modo dev),
/// confere seed de login e o CRUD completo das tres tabelas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SqliteAppDatabase db;

  setUp(() async {
    db = SqliteAppDatabase();
    await db.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  tearDownAll(() async {
    // Remove o arquivo criado pelo teste para nao poluir execucoes futuras.
    try {
      final path = p.join(await getDatabasesPath(), 'veterinario.db');
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // limpeza e best-effort
    }
  });

  test('seed: admin padrao consegue fazer login', () async {
    final auth = AuthRepositoryImpl(FuncionarioDatasourceImpl(db));
    final usuario = await auth.login('admin', 'admin123');
    expect(usuario, isNotNull);
    expect(usuario!.cargo, 'Administrador');
    expect(usuario.usuario, 'admin');

    // E-mail continua aceito como alternativa (cadastros antigos).
    expect(await auth.login('admin@veterinario.com', 'admin123'), isNotNull);
    expect(await auth.login('admin', 'errada'), isNull);
  });

  test('CRUD cliente + agendamento usando o seed', () async {
    final clienteRepo = ClienteRepositoryImpl(ClienteDatasourceImpl(db));
    final funcionarioDatasource = FuncionarioDatasourceImpl(db);
    final agendamentoRepo = AgendamentoRepositoryImpl(
      AgendamentoDatasourceImpl(db),
    );

    final cliente = await clienteRepo.save(
      const Cliente(
        nome: 'Cliente Teste Integracao',
        telefone: '11911110000',
        email: 'teste.integracao@email.com',
      ),
    );
    expect(cliente.id, isNotNull);

    final encontrados = await clienteRepo.getAll(search: 'Teste Integracao');
    expect(encontrados.any((c) => c.id == cliente.id), isTrue);

    final veterinario = await funcionarioDatasource.fetchByEmail(
      'maria@veterinario.com',
    );
    expect(veterinario, isNotNull);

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

    final todas = await agendamentoRepo.getAll();
    expect(todas.any((a) => a.id == visita.id && a.pet == 'Rex'), isTrue);

    // Comprovante do servico realizado para este cliente.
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
    final doCliente = await comprovanteRepo.getAll(clienteId: cliente.id!);
    expect(doCliente.any((c) => c.id == recibo.id && c.valor == 180.5), isTrue);

    await comprovanteRepo.delete(recibo.id!);
    await agendamentoRepo.delete(visita.id!);
    await clienteRepo.delete(cliente.id!);
  });
}
