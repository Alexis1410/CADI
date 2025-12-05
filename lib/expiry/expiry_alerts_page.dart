import 'package:flutter/material.dart';

import '../models/expiry_settings.dart';
import '../repositories/inventory_repository.dart';

class ExpiryAlertsPage extends StatefulWidget {
  const ExpiryAlertsPage({super.key});

  @override
  State<ExpiryAlertsPage> createState() => _ExpiryAlertsPageState();
}

class _ExpiryAlertsPageState extends State<ExpiryAlertsPage> {
  late int _remateDays;
  late int _criticoDays;

  @override
  void initState() {
    super.initState();
    final settings = ExpirySettings();
    _remateDays = settings.remateDaysBefore;
    _criticoDays = settings.criticoDaysAfter;
  }

  void _saveSettings() {
    final settings = ExpirySettings()
      ..remateDaysBefore = _remateDays
      ..criticoDaysAfter = _criticoDays;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Umbrales de caducidad aplicados en CADI.'),
      ),
    );

    // Si tu repositorio recalcula usando ExpirySettings,
    // este setState fuerza a redibujar el resumen de abajo.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final repo = InventoryRepository();

    final remateCount = repo.paraRemate.length;
    final caducadosCount = repo.caducados.length;
    final criticosCount = repo.criticos.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas de caducidad'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final texto = _buildResumenTexto(
                _remateDays,
                _criticoDays,
                remateCount,
                caducadosCount,
                criticosCount,
              );
              _shareTexto(context, texto);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuración de umbrales',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajusta cuántos días antes y después de la fecha de caducidad '
              'se deben marcar los productos como “Remate” o “Crítico”. '
              'Estos valores se usan en toda la app CADI.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // ---------- CARD REMATE ----------
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.local_offer, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Zona de remate',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Se considera REMATE cuando faltan '
                      '$_remateDays día(s) para que el producto caduque.',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Slider(
                      min: 0,
                      max: 14,
                      divisions: 14,
                      value: _remateDays.toDouble(),
                      label: '$_remateDays',
                      activeColor: Colors.orange,
                      onChanged: (v) {
                        setState(() => _remateDays = v.round());
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Chip(
                        label: Text(
                          '${_remateDays.toInt()} días antes',
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ---------- CARD CRÍTICO ----------
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.warning_amber_rounded, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Zona crítica',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Se considera CRÍTICO cuando han pasado '
                      '$_criticoDays día(s) después de la fecha de caducidad.',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Slider(
                      min: 0,
                      max: 30,
                      divisions: 30,
                      value: _criticoDays.toDouble(),
                      label: '$_criticoDays',
                      activeColor: Colors.red,
                      onChanged: (v) {
                        setState(() => _criticoDays = v.round());
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Chip(
                        label: Text(
                          '${_criticoDays.toInt()} días después',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // BOTONES
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('Aplicar a CADI'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _remateDays = 3;
                      _criticoDays = 0;
                    });
                    _saveSettings();
                  },
                  child: const Text('Restablecer sugerido'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Cómo interpreta CADI estos estados',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            _leyenda(
              color: Colors.green,
              titulo: 'OK',
              descripcion:
                  'Producto dentro de fecha y todavía lejos del umbral de remate.',
            ),
            _leyenda(
              color: Colors.orange,
              titulo: 'Remate',
              descripcion:
                  'Producto cerca de caducar (menos de $_remateDays día(s)).',
            ),
            _leyenda(
              color: Colors.red,
              titulo: 'Caducado',
              descripcion:
                  'Fecha de caducidad ya pasó, pero dentro del rango crítico.',
            ),
            _leyenda(
              color: Colors.red.shade900,
              titulo: 'Crítico',
              descripcion:
                  'Producto caducado desde hace más de $_criticoDays día(s).',
            ),

            const SizedBox(height: 24),

            const Text(
              'Vista rápida con esta configuración',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: [
                    _resumenFila(
                      icon: Icons.local_offer,
                      color: Colors.orange,
                      titulo: 'En remate',
                      valor: remateCount,
                    ),
                    const SizedBox(height: 8),
                    _resumenFila(
                      icon: Icons.event_busy,
                      color: Colors.red,
                      titulo: 'Caducados',
                      valor: caducadosCount,
                    ),
                    const SizedBox(height: 8),
                    _resumenFila(
                      icon: Icons.priority_high_rounded,
                      color: Colors.red.shade900,
                      titulo: 'Críticos',
                      valor: criticosCount,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------- Helpers de UI -------

  Widget _leyenda({
    required Color color,
    required String titulo,
    required String descripcion,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 8, backgroundColor: color),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87),
                children: [
                  TextSpan(
                    text: '$titulo: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: descripcion),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resumenFila({
    required IconData icon,
    required Color color,
    required String titulo,
    required int valor,
  }) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(titulo)),
        Text(
          valor.toString(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // ------- Helpers para compartir -------

  String _buildResumenTexto(
    int remateDays,
    int criticoDays,
    int remate,
    int caducados,
    int criticos,
  ) {
    final buffer = StringBuffer()
      ..writeln('Configuración de alertas CADI')
      ..writeln('')
      ..writeln('Remate: $remateDays día(s) antes de caducar.')
      ..writeln('Crítico: $criticoDays día(s) después de caducar.')
      ..writeln('')
      ..writeln('Con esta configuración:')
      ..writeln('- Productos en remate: $remate')
      ..writeln('- Productos caducados: $caducados')
      ..writeln('- Productos críticos: $criticos');

    return buffer.toString();
  }

  void _shareTexto(BuildContext context, String text) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Texto para compartir'),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}