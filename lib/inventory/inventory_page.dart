import 'package:flutter/material.dart';

import '../repositories/inventory_repository.dart';
import '../models/product.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  bool _altaPrioridadPrimero = true;

  @override
  Widget build(BuildContext context) {
    final repo = InventoryRepository();

    // Listas base
    final criticos = repo.criticos;
    final caducados = repo.caducados;
    final remate = repo.paraRemate;
    final ok = repo.ok;

    // Evitar que un producto salga en 2 grupos:
    final caducadosNoCriticos =
        caducados.where((p) => !criticos.contains(p)).toList();

    // Secciones por prioridad
    final secciones = <_InventarioSection>[
      _InventarioSection(
        titulo: 'Críticos y caducados',
        descripcion: 'Productos con atención inmediata.',
        color: Colors.red,
        productos: [...criticos, ...caducadosNoCriticos],
      ),
      _InventarioSection(
        titulo: 'Para remate',
        descripcion: 'Productos próximos a caducar.',
        color: Colors.orange,
        productos: remate,
      ),
      _InventarioSection(
        titulo: 'En fecha (OK)',
        descripcion: 'Productos dentro de fecha.',
        color: Colors.green,
        productos: ok,
      ),
    ];

    final seccionesOrdenadas = _altaPrioridadPrimero
        ? secciones
        : secciones.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          PopupMenuButton<bool>(
            initialValue: _altaPrioridadPrimero,
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() => _altaPrioridadPrimero = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem<bool>(
                value: true,
                child: Text('Alta prioridad primero'),
              ),
              const PopupMenuItem<bool>(
                value: false,
                child: Text('Baja prioridad primero'),
              ),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: seccionesOrdenadas.length,
        itemBuilder: (context, index) {
          final sec = seccionesOrdenadas[index];
          if (sec.productos.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(sec),
              const SizedBox(height: 8),
              ...sec.productos.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildProductCard(context, p, sec.color),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  // ===== UI helpers =====

  Widget _buildSectionHeader(_InventarioSection sec) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: sec.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          sec.titulo,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, Product p, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showActions(context, p),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // iconito de estado
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Código: ${p.codigo}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Caducidad: ${_formatFecha(p.caducidad)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Stock',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '${p.stock}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== Acciones: ver / editar =====

  void _showActions(BuildContext context, Product p) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Ver información'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showInfoDialog(context, p);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Editar stock'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showEditStockDialog(context, p);
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancelar'),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showInfoDialog(BuildContext context, Product p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.nombre),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Código: ${p.codigo}'),
            const SizedBox(height: 4),
            Text('Categoría: ${p.categoria}'),
            const SizedBox(height: 4),
            Text('Stock: ${p.stock}'),
            const SizedBox(height: 4),
            Text('Caducidad: ${_formatFecha(p.caducidad)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showEditStockDialog(BuildContext context, Product p) {
    final repo = InventoryRepository();
    final controller = TextEditingController(text: p.stock.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Editar stock – ${p.nombre}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nuevo stock',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un número válido')),
                );
                return;
              }
              final actualizado = Product(
                codigo: p.codigo,
                nombre: p.nombre,
                categoria: p.categoria,
                stock: value,
                caducidad: p.caducidad,
              );
              repo.upsert(actualizado);
              Navigator.pop(context);
              setState(() {}); // refrescar lista
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  String _formatFecha(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }
}

class _InventarioSection {
  final String titulo;
  final String descripcion;
  final Color color;
  final List<Product> productos;

  _InventarioSection({
    required this.titulo,
    required this.descripcion,
    required this.color,
    required this.productos,
  });
}