import 'package:flutter/material.dart';

import '../repositories/inventory_repository.dart';
import '../models/product.dart';
import '../models/expiry_settings.dart';
import '../inventory/product_form_screen.dart'; // para ver/editar el producto

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selectedDate = DateTime.now();
  _Estado? _filtroEstado; // null = mostrar todos

  @override
  Widget build(BuildContext context) {
    final repo = InventoryRepository();
    final settings = ExpirySettings();

    // Productos que caducan exactamente en la fecha seleccionada
    final productos = repo.products
        .where((p) => _sameDay(p.caducidad, _selectedDate))
        .toList();

    // Clasificar según umbrales (OK / Remate / Caducado)
    int okCount = 0;
    int remateCount = 0;
    int caducadosCount = 0;

    for (final p in productos) {
      final info = _estadoProducto(p, settings, _selectedDate);
      switch (info.estado) {
        case _Estado.ok:
          okCount++;
          break;
        case _Estado.remate:
          remateCount++;
          break;
        case _Estado.caducado:
          caducadosCount++;
          break;
      }
    }

    // Aplicar filtro por estado (si hay)
    final productosFiltrados = _filtroEstado == null
        ? productos
        : productos.where((p) {
            final info = _estadoProducto(p, settings, _selectedDate);
            return info.estado == _filtroEstado;
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario de caducidades'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          // ---------- CALENDARIO EN CARD ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${_monthName(_selectedDate.month)} ${_selectedDate.year}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 260,
                      child: CalendarDatePicker(
                        firstDate: DateTime(DateTime.now().year - 1),
                        lastDate: DateTime(DateTime.now().year + 2),
                        initialDate: _selectedDate,
                        currentDate: DateTime.now(),
                        onDateChanged: (date) {
                          setState(() {
                            _selectedDate = date;
                            _filtroEstado = null; // reset filtro al cambiar día
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ---------- TÍTULO + RESUMEN ----------
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Productos que caducan el ${_formatDate(_selectedDate)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _EstadoChip(
                  label: 'OK',
                  value: okCount,
                  color: Colors.green,
                  selected: _filtroEstado == _Estado.ok,
                  onTap: () {
                    setState(() {
                      _filtroEstado =
                          _filtroEstado == _Estado.ok ? null : _Estado.ok;
                    });
                  },
                ),
                _EstadoChip(
                  label: 'Remate',
                  value: remateCount,
                  color: Colors.orange,
                  selected: _filtroEstado == _Estado.remate,
                  onTap: () {
                    setState(() {
                      _filtroEstado = _filtroEstado == _Estado.remate
                          ? null
                          : _Estado.remate;
                    });
                  },
                ),
                _EstadoChip(
                  label: 'Caducados',
                  value: caducadosCount,
                  color: Colors.red,
                  selected: _filtroEstado == _Estado.caducado,
                  onTap: () {
                    setState(() {
                      _filtroEstado = _filtroEstado == _Estado.caducado
                          ? null
                          : _Estado.caducado;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),
          const Divider(height: 1),

          // ---------- LISTA DE PRODUCTOS ----------
          Expanded(
            child: productosFiltrados.isEmpty
                ? const Center(
                    child: Text('No hay productos para esta fecha.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: productosFiltrados.length,
                    itemBuilder: (context, index) {
                      final p = productosFiltrados[index];
                      final info =
                          _estadoProducto(p, settings, _selectedDate);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: info.color,
                            child: Icon(info.icon, color: Colors.white),
                          ),
                          title: Text(p.nombre),
                          subtitle: Text(
                            'Código: ${p.codigo} · Stock: ${p.stock}\n'
                            'Estado: ${info.label} · Caduca: ${_formatDate(p.caducidad)}',
                          ),
                          isThreeLine: true,
                          trailing: Chip(
                            label: Text(info.label),
                            backgroundColor: info.color.withOpacity(0.15),
                            labelStyle: TextStyle(
                              color: info.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductFormScreen(
                                  initialProduct: p,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _monthName(int m) {
    const meses = [
      '',
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return meses[m];
  }

  /// Devuelve color, icono y label según la caducidad y los umbrales.
  _EstadoInfo _estadoProducto(
    Product p,
    ExpirySettings settings,
    DateTime referencia,
  ) {
    final dayRef = DateTime(referencia.year, referencia.month, referencia.day);
    final dayCad =
        DateTime(p.caducidad.year, p.caducidad.month, p.caducidad.day);

    final diff = dayCad.difference(dayRef).inDays;

    if (dayCad.isBefore(dayRef)) {
      // Ya caducó
      return _EstadoInfo(
        estado: _Estado.caducado,
        label: 'Caducado',
        color: Colors.red,
        icon: Icons.warning_amber_outlined,
      );
    }

    if (diff >= 0 && diff <= settings.remateDaysBefore) {
      // Dentro rango de remate
      return _EstadoInfo(
        estado: _Estado.remate,
        label: 'Remate',
        color: Colors.orange,
        icon: Icons.local_offer_outlined,
      );
    }

    // Sigue OK
    return _EstadoInfo(
      estado: _Estado.ok,
      label: 'OK',
      color: Colors.green,
      icon: Icons.check_circle_outline,
    );
  }
}

/// Representa el estado lógico del producto (para este contexto).
enum _Estado { ok, remate, caducado }

/// Datos visuales para un estado: label, color e icono.
class _EstadoInfo {
  final _Estado estado;
  final String label;
  final Color color;
  final IconData icon;

  _EstadoInfo({
    required this.estado,
    required this.label,
    required this.color,
    required this.icon,
  });
}

/// Chip filtrable para mostrar conteos (OK / Remate / Caducados).
class _EstadoChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _EstadoChip({
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: CircleAvatar(
        backgroundColor: color,
        radius: 6,
      ),
      label: Text('$label · $value'),
      selectedColor: color.withOpacity(0.15),
      labelStyle: TextStyle(
        color: selected ? color : Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}