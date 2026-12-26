import 'package:veterinario/domain/entities/agendamento.dart';
import 'package:veterinario/domain/entities/cliente.dart';
import 'package:veterinario/domain/entities/comprovante.dart';
import 'package:veterinario/domain/entities/funcionario.dart';
import 'package:veterinario/domain/repositories/agendamento_repository.dart';
import 'package:veterinario/domain/repositories/auth_repository.dart';
import 'package:veterinario/domain/repositories/cliente_repository.dart';
import 'package:veterinario/domain/repositories/comprovante_repository.dart';
import 'package:veterinario/domain/repositories/funcionario_repository.dart';

/// Repositorios em memoria para testes (sem banco).
class FakeClienteRepository implements ClienteRepository {
  final List<Cliente> items = [
    const Cliente(
      id: 1,
      nome: 'Joao Pereira',
      telefone: '11977770002',
      email: 'joao@email.com',
    ),
    const Cliente(
      id: 2,
      nome: 'Ana Souza',
      telefone: '11966660003',
      email: 'ana@email.com',
    ),
  ];
  int _nextId = 3;

  @override
  Future<List<Cliente>> getAll({String search = ''}) async {
    final term = search.toLowerCase();
    return items
        .where(
          (c) =>
              term.isEmpty ||
              c.nome.toLowerCase().contains(term) ||
              c.email.toLowerCase().contains(term),
        )
        .toList();
  }

  @override
  Future<Cliente?> getById(int id) async =>
      items.where((c) => c.id == id).firstOrNull;

  @override
  Future<Cliente> save(Cliente cliente) async {
    if (cliente.isNew) {
      final saved = cliente.copyWith(id: _nextId++);
      items.add(saved);
      return saved;
    }
    final index = items.indexWhere((c) => c.id == cliente.id);
    items[index] = cliente;
    return cliente;
  }

  @override
  Future<void> delete(int id) async => items.removeWhere((c) => c.id == id);
}

class FakeFuncionarioRepository implements FuncionarioRepository {
  final List<Funcionario> items = [
    const Funcionario(
      id: 1,
      nome: 'Administrador',
      cargo: 'Administrador',
      telefone: '11999990000',
      email: 'admin@veterinario.com',
      usuario: 'admin',
      senha: 'admin123',
    ),
  ];
  int _nextId = 2;

  @override
  Future<List<Funcionario>> getAll({String search = ''}) async => items;

  @override
  Future<Funcionario?> getById(int id) async =>
      items.where((f) => f.id == id).firstOrNull;

  @override
  Future<Funcionario?> getByEmail(String email) async =>
      items.where((f) => f.email == email).firstOrNull;

  @override
  Future<Funcionario?> getByUsuario(String usuario) async =>
      items.where((f) => f.usuario == usuario).firstOrNull;

  @override
  Future<Funcionario> save(Funcionario funcionario) async {
    if (funcionario.isNew) {
      final saved = funcionario.copyWith(id: _nextId++);
      items.add(saved);
      return saved;
    }
    return funcionario;
  }

  @override
  Future<void> delete(int id) async => items.removeWhere((f) => f.id == id);
}

class FakeAgendamentoRepository implements AgendamentoRepository {
  final List<Agendamento> items = [];

  @override
  Future<List<Agendamento>> getAll() async => items;

  @override
  Future<Agendamento> save(Agendamento agendamento) async {
    items.add(agendamento.copyWith(id: items.length + 1));
    return agendamento;
  }

  @override
  Future<void> updateStatus(int id, AgendamentoStatus status) async {}

  @override
  Future<void> delete(int id) async => items.removeWhere((a) => a.id == id);
}

class FakeComprovanteRepository implements ComprovanteRepository {
  final List<Comprovante> items = [];
  int _nextId = 1;

  @override
  Future<List<Comprovante>> getAll({int? clienteId}) async => items
      .where((c) => clienteId == null || c.clienteId == clienteId)
      .toList();

  @override
  Future<Comprovante> save(Comprovante comprovante) async {
    if (comprovante.isNew) {
      final saved = comprovante.copyWith(id: _nextId++);
      items.add(saved);
      return saved;
    }
    return comprovante;
  }

  @override
  Future<void> delete(int id) async => items.removeWhere((c) => c.id == id);
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._funcionarios);

  final FakeFuncionarioRepository _funcionarios;

  @override
  Future<Funcionario?> login(String usuario, String senha) async {
    final id = usuario.trim().toLowerCase();
    final f =
        await _funcionarios.getByUsuario(id) ??
        await _funcionarios.getByEmail(id);
    return (f != null && f.ativo && f.senha == senha) ? f : null;
  }
}
