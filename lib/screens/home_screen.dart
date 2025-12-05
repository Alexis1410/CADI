import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 👇 importa las pantallas desde sus carpetas reales
import '../inventory/scanner_screen.dart';
import '../inventory/inventory_page.dart';
import '../mermas/mermas_page.dart';
import '../dashboard/dashboard_page.dart';
import '../expiry/calendar_page.dart';
import '../auth/login_screen.dart';
import 'settings_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _go(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final tiles = <_HomeTile>[
      _HomeTile(
        label: 'Escanear',
        iconAsset: 'assets/icons/scanner.png',
        builder: () => const ScannerScreen(),
        subtitle: 'Registrar caducidad por código.',
      ),
      _HomeTile(
        label: 'Inventario',
        iconAsset: 'assets/icons/inventario.png',
        builder: () => const InventoryPage(),
        subtitle: 'Ver y editar productos.',
      ),
      _HomeTile(
        label: 'Mermas',
        iconAsset: 'assets/icons/remate.png',
        builder: () => const MermasPage(),
        subtitle: 'Control de mermas y vencidos.',
      ),
      _HomeTile(
        label: 'Dashboard',
        iconAsset: 'assets/icons/Dashboard.png',
        builder: () => const DashboardPage(),
        subtitle: 'KPIs de caducidad.',
      ),
      _HomeTile(
        label: 'Calendario',
        iconAsset: 'assets/icons/calendario.png',
        builder: () => const CalendarPage(),
        subtitle: 'Ver productos por día de caducidad.',
      ),
    ];

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 900
        ? 4
        : width > 600
            ? 3
            : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CADI'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.person_outline),
            onSelected: (value) async {
              if (value == 'version') {
                showAboutDialog(
                  context: context,
                  applicationName: 'CADI',
                  applicationVersion: '1.0.0',
                );
              } else if (value == 'ajustes') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              } else if (value == 'logout') {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: ListTile(
                  leading: const CircleAvatar(
                    radius: 18,
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(
                    user?.displayName?.isNotEmpty == true
                        ? user!.displayName!
                        : 'Usuario',
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    user?.email ?? '',
                    style: const TextStyle(fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'version',
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Versión de la app'),
                  subtitle: Text('1.0.0'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'ajustes',
                child: ListTile(
                  leading: Icon(Icons.settings_outlined),
                  title: Text('Ajustes generales'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar sesión'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: GridView.count(
            padding: const EdgeInsets.all(16),
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            // 🔑 Más alto que ancho para evitar overflow del texto
            childAspectRatio: 0.85,
            children: tiles
                .map(
                  (t) => _HomeMenuCard(
                    tile: t,
                    onTap: () => _go(context, t.builder()),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _HomeTile {
  final String label;
  final String iconAsset;
  final Widget Function() builder;
  final String subtitle;

  _HomeTile({
    required this.label,
    required this.iconAsset,
    required this.builder,
    required this.subtitle,
  });
}

class _HomeMenuCard extends StatefulWidget {
  final _HomeTile tile;
  final VoidCallback onTap;

  const _HomeMenuCard({
    required this.tile,
    required this.onTap,
    super.key,
  });

  @override
  State<_HomeMenuCard> createState() => _HomeMenuCardState();
}

class _HomeMenuCardState extends State<_HomeMenuCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 400;
    final iconSize = isSmall ? 46.0 : 56.0;
    final titleSize = isSmall ? 14.0 : 16.0;
    final subtitleSize = isSmall ? 11.0 : 12.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _hovering ? 1.03 : 1.0,
        child: Card(
          elevation: _hovering ? 6 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    widget.tile.iconAsset,
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.tile.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: titleSize,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: Text(
                      widget.tile.subtitle,
                      style: TextStyle(
                        fontSize: subtitleSize,
                        color: Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                      softWrap: true,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}