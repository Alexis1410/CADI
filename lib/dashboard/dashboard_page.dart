import 'package:flutter/material.dart';

import '../movements/transferencias_page.dart';
import '../movements/cambios_fisicos_page.dart';
import '../movements/devoluciones_page.dart';
import '../movements/remates_manager_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  void _go(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = <_DashCard>[
      _DashCard(
        title: 'Transferencias',
        subtitle: 'Movimiento entre áreas',
        icon: Icons.compare_arrows_rounded,
        color: Colors.blue.shade100,
        builder: () => const TransferenciasPage(),
      ),
      _DashCard(
        title: 'Cambios físicos',
        subtitle: 'Ajustes internos de producto',
        icon: Icons.swap_horiz_rounded,
        color: Colors.purple.shade100,
        builder: () => const CambiosFisicosPage(),
      ),
      _DashCard(
        title: 'Devoluciones',
        subtitle: 'Regreso de mercancía',
        icon: Icons.undo_rounded,
        color: Colors.orange.shade100,
        builder: () => const DevolucionesPage(),
      ),
      _DashCard(
        title: 'Remates',
        subtitle: 'Productos con precio especial',
        icon: Icons.local_offer_outlined,
        color: Colors.red.shade100,
        builder: () => const RematesManagerPage(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard CADI'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final c = cards[index];
              return _DashboardCard(
                card: c,
                onTap: () => _go(context, c.builder()),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DashCard {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget Function() builder;

  _DashCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });
}

class _DashboardCard extends StatelessWidget {
  final _DashCard card;
  final VoidCallback onTap;

  const _DashboardCard({
    super.key,
    required this.card,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min, // <- clave para que no haga overflow
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: card.color,
                child: Icon(
                  card.icon,
                  size: 26,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                card.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                card.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}