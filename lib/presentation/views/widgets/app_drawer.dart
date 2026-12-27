import 'package:flutter/material.dart';

import '../../../domain/entities/funcionario.dart';

/// Menu lateral (NavigationDrawer) do app.
/// Indices: 0 Inicio, 1 Clientes, 2 Funcionarios, 3 Agendamentos,
/// 4 Comprovantes, 5 Identificacao, 6 Conversao, 7 Catalogo (caes),
/// 8 Multiraca, 9 Configuracoes.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.usuarioLogado,
    required this.selectedIndex,
    required this.onSelect,
    required this.onLogout,
  });

  final Funcionario? usuarioLogado;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  static const _destinations = <(IconData, String)>[
    (Icons.home_outlined, 'Inicio'),
    (Icons.people_alt_outlined, 'Clientes'),
    (Icons.badge_outlined, 'Funcionarios'),
    (Icons.calendar_month_outlined, 'Agendamentos'),
    (Icons.receipt_long_outlined, 'Comprovantes'),
    (Icons.photo_camera_outlined, 'Identificacao'),
    (Icons.swap_horiz_outlined, 'Conversao'),
    (Icons.menu_book_outlined, 'Catalogo'),
    (Icons.favorite_outline, 'Multiraça'),
    (Icons.settings_outlined, 'Configurações'),
  ];

  @override
  Widget build(BuildContext context) {
    final usuario = usuarioLogado;
    return NavigationDrawer(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        onSelect(index);
        Navigator.pop(context); // fecha o menu lateral
      },
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.pets, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      usuario?.nome ?? 'Veterinario',
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      usuario?.cargo ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        ..._destinations.indexed.map((entry) {
          final (index, (icon, label)) = entry;
          return NavigationDrawerDestination(
            icon: Icon(icon),
            label: Text(label),
          );
        }),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sair'),
          onTap: onLogout,
        ),
      ],
    );
  }
}
