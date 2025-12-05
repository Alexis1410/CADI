import 'package:flutter/material.dart';

import '../repositories/inventory_repository.dart';
import '../models/product.dart';

class ExpiryCalendarPage extends StatefulWidget {
  const ExpiryCalendarPage({super.key});

  @override
  State<ExpiryCalendarPage> createState() => _ExpiryCalendarPageState();
}

class _ExpiryCalendarPageState extends State<ExpiryCalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final repo = InventoryRepository();
    final productos = repo.products;

    // Productos que caducan exactamente el día seleccionado
    final productosEnFecha = productos.where((p) {
      return p.caducidad.year == _selectedDay.year &&
          p.caducidad.month == _selectedDay.month &&
          p.caducidad.day == _selectedDay.day;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario de caducidades'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== Calendario muy simple “casero” =====
          _MonthHeader(
            focusedDay: _focusedDay,
            onPrev: () {
              setState(() {
                _focusedDay = DateTime(
                  _focusedDay.year,
                  _focusedDay.month - 1,
                  1,
                );
              });
            },
            onNext: () {
              setState(() {
                _focusedDay = DateTime(
                  _focusedDay.year,
                  _focusedDay.month + 1,
                  1,
                );
              });
            },
          ),
          const SizedBox(height: 8),
          _WeekDaysRow(),
          const SizedBox(height: 4),
          Expanded(
            flex: 2,
            child: _MonthGrid(
              focusedDay: _focusedDay,
              selectedDay: _selectedDay,
              onSelected: (day) {
                setState(() {
                  _selectedDay = day;
                });
              },
              productos: productos,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Productos que caducan el '
              '${_formatDate(_selectedDay)}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: productosEnFecha.isEmpty
                ? const Center(
                    child: Text('No hay productos para esta fecha.'),
                  )
                : ListView.builder(
                    itemCount: productosEnFecha.length,
                    itemBuilder: (_, i) {
                      final p = productosEnFecha[i];
                      return ListTile(
                        title: Text(p.nombre),
                        subtitle: Text(
                            'Código: ${p.codigo} · Stock: ${p.stock}'),
                        trailing: Text(_formatDate(p.caducidad)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ====== Widgets de calendario muy básicos ======

class _MonthHeader extends StatelessWidget {
  final DateTime focusedDay;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _MonthHeader({
    required this.focusedDay,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final monthText =
        '${monthNames[focusedDay.month - 1]} ${focusedDay.year}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrev,
          ),
          Expanded(
            child: Center(
              child: Text(
                monthText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _WeekDaysRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: days
            .map(
              (d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime selectedDay;
  final void Function(DateTime) onSelected;
  final List<Product> productos;

  const _MonthGrid({
    required this.focusedDay,
    required this.selectedDay,
    required this.onSelected,
    required this.productos,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth =
        DateTime(focusedDay.year, focusedDay.month, 1);
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0-6 empezando domingo
    final daysInMonth =
        DateTime(focusedDay.year, focusedDay.month + 1, 0).day;

    final totalCells = firstWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(rows, (row) {
          return Expanded(
            child: Row(
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final dayNumber = cellIndex - firstWeekday + 1;

                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return Expanded(child: Container());
                }

                final dayDate =
                    DateTime(focusedDay.year, focusedDay.month, dayNumber);

                final isSelected = dayDate.year == selectedDay.year &&
                    dayDate.month == selectedDay.month &&
                    dayDate.day == selectedDay.day;

                // ¿hay productos que caducan este día?
                final tieneProductos = productos.any((p) =>
                    p.caducidad.year == dayDate.year &&
                    p.caducidad.month == dayDate.month &&
                    p.caducidad.day == dayDate.day);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelected(dayDate),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.deepPurple
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '$dayNumber',
                            style: TextStyle(
                              color:
                                  isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          if (tieneProductos)
                            Positioned(
                              bottom: 6,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.deepPurple,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}