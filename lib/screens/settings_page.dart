import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../expiry/expiry_alerts_page.dart';
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Por ahora son solo ajustes en memoria (demo)
  bool _notificacionesCaducidad = true;
  bool _mostrarProductosOk = true;
  bool _mostrarSoloCriticos = false;
  String _nombreSucursal = 'Sucursal principal';

  // ✅ Controller correcto (no crearlo en build)
  late final TextEditingController _sucursalController;

  @override
  void initState() {
    super.initState();
    _sucursalController = TextEditingController(text: _nombreSucursal);
  }

  @override
  void dispose() {
    _sucursalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes generales'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // === SECCIÓN USUARIO ===
          Text(
            'Usuario',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person_outline),
              ),
              title: Text(
                user?.displayName?.isNotEmpty == true
                    ? user!.displayName!
                    : 'Usuario',
              ),
              subtitle: Text(user?.email ?? 'Sin correo'),
            ),
          ),

          const SizedBox(height: 24),

          // === SECCIÓN TIENDA / SUCURSAL ===
          Text(
            'Tienda / sucursal',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Nombre de la sucursal',
                  hintText: 'Ej. Soriana – Cocina caliente',
                ),
                controller: _sucursalController,
                onChanged: (value) {
                  _nombreSucursal = value;
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          // === SECCIÓN ALERTAS (configuración avanzada) ===
          Text(
            'Alertas de caducidad',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber_outlined,
                  color: Colors.orange),
              title: const Text('Umbrales de remate y crítico'),
              subtitle: const Text(
                  'Define desde cuántos días antes/después se marcan los productos.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ExpiryAlertsPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // === SECCIÓN ALERTAS BÁSICAS / VISUALIZACIÓN ===
          Text(
            'Alertas y visualización',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Notificaciones de caducidad'),
                  subtitle: const Text(
                      'Permitir recordatorios internos de productos por vencer.'),
                  value: _notificacionesCaducidad,
                  onChanged: (v) {
                    setState(() => _notificacionesCaducidad = v);
                  },
                ),
                const Divider(height: 0),
                SwitchListTile(
                  title: const Text('Mostrar productos OK en Dashboard'),
                  subtitle: const Text(
                      'Incluye los productos en fecha dentro de los KPIs.'),
                  value: _mostrarProductosOk,
                  onChanged: (v) {
                    setState(() => _mostrarProductosOk = v);
                  },
                ),
                const Divider(height: 0),
                SwitchListTile(
                  title: const Text('Mostrar solo críticos en reportes'),
                  subtitle: const Text(
                      'Al compartir, priorizar remate y caducados.'),
                  value: _mostrarSoloCriticos,
                  onChanged: (v) {
                    setState(() => _mostrarSoloCriticos = v);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // === SECCIÓN INFO RÁPIDA ===
          Text(
            'Información',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Versión de la aplicación'),
              subtitle: const Text('1.0.0 (demo local)'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'CADI',
                  applicationVersion: '1.0.0',
                );
              },
            ),
          ),

          const SizedBox(height: 16),
          Text(
            'Nota: por ahora estos ajustes son de demostración y no se guardan en la nube. '
            'En una versión con backend / Firestore se podrían guardar por usuario y sucursal.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}