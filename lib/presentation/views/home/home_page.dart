import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/app_dependencies.dart';
import '../../viewmodels/sessao_viewmodel.dart';
import '../agendamentos/agendamento_page.dart';
import '../catalogo/catalogo_page.dart';
import '../clientes/cliente_page.dart';
import '../config/configuracao_page.dart';
import '../conversao/conversao_page.dart';
import '../comprovantes/comprovante_page.dart';
import '../dashboard/dashboard_page.dart';
import '../funcionarios/funcionario_page.dart';
import '../identificacao/identificacao_page.dart';
import '../multiraca/multiraca_page.dart';
import '../login/login_page.dart';
import '../widgets/app_drawer.dart';

/// Casca principal do app apos o login: AppBar + menu lateral (drawer)
/// + secao selecionada no corpo. Cada secao e uma View independente.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const _titles = [
    'Inicio',
    'Clientes',
    'Funcionarios',
    'Agendamentos',
    'Comprovantes',
    'Identificacao',
    'Conversao',
    'Catalogo',
    'Multiraça',
    'Configurações',
  ];

  void _logout() {
    context.read<SessaoViewModel>().logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginPage(dependencies: widget.dependencies),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    final usuario = context.watch<SessaoViewModel>().usuarioLogado;

    final sections = <Widget>[
      DashboardPage(dependencies: deps),
      ClientePage(dependencies: deps),
      FuncionarioPage(dependencies: deps),
      AgendamentoPage(dependencies: deps),
      ComprovantePage(dependencies: deps),
      IdentificacaoPage(dependencies: deps),
      const ConversaoPage(),
      CatalogoPage(dependencies: deps),
      MultiracaPage(dependencies: deps),
      ConfiguracaoPage(dependencies: deps),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      drawer: AppDrawer(
        usuarioLogado: usuario,
        selectedIndex: _selectedIndex,
        onSelect: (index) => setState(() => _selectedIndex = index),
        onLogout: _logout,
      ),
      // IndexedStack mantem as telas vivas ao trocar de secao.
      body: IndexedStack(index: _selectedIndex, children: sections),
    );
  }
}
