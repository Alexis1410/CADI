import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../repositories/inventory_repository.dart';
import '../models/product.dart';

class MermasPage extends StatelessWidget {
  /// 0 = "Próximo remate"
  /// 1 = "Caducados (merma)"
  final int initialTabIndex;

  const MermasPage({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final repo = InventoryRepository();
    final paraRemate = repo.paraRemate;
    final caducados = repo.caducados;

    // Nos aseguramos de que esté entre 0 y 1
    final safeIndex = initialTabIndex.clamp(0, 1);

    return DefaultTabController(
      length: 2,
      initialIndex: safeIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mermas y remates'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Próximo remate'),
              Tab(text: 'Caducados (merma)'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                final resumen = _buildResumenTexto(paraRemate, caducados);
                _shareTexto(context, resumen);
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _MermasList(
              productos: paraRemate,
              tipo: MermasTipo.remate,
            ),
            _MermasList(
              productos: caducados,
              tipo: MermasTipo.caducado,
            ),
          ],
        ),
      ),
    );
  }
}

enum MermasTipo { remate, caducado }

class _MermasList extends StatelessWidget {
  final List<Product> productos;
  final MermasTipo tipo;

  const _MermasList({
    required this.productos,
    required this.tipo,
  });

  @override
  Widget build(BuildContext context) {
    if (productos.isEmpty) {
      return const Center(
        child: Text('No hay productos en esta categoría.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: productos.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final p = productos[index];
        return _MermasCard(product: p, tipo: tipo);
      },
    );
  }
}

class _MermasCard extends StatelessWidget {
  final Product product;
  final MermasTipo tipo;

  const _MermasCard({
    required this.product,
    required this.tipo,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = product.caducidad.difference(now).inDays;
    final diasTexto = diff == 0
        ? '0 día(s)'
        : diff > 0
            ? '$diff día(s)'
            : '${diff.abs()} día(s)';

    final isRemate = tipo == MermasTipo.remate;
    final icon = isRemate ? Icons.local_offer : Icons.warning_rounded;
    final iconColor = isRemate ? Colors.orange : Colors.red;

    final recomendacion = isRemate
        ? 'Se recomienda remate interno / oferta.'
        : 'Se recomienda merma / devolución.';

    final mensaje = isRemate
        ? 'Vence en $diasTexto.'
        : 'Vencido hace $diasTexto.';

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _mostrarDetalle(context, product, tipo),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: iconColor.withOpacity(0.12),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$mensaje $recomendacion',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Stock: ${product.stock}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(product.caducidad),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Detalle en BottomSheet ==== //

void _mostrarDetalle(
  BuildContext context,
  Product p,
  MermasTipo tipo,
) {
  final now = DateTime.now();
  final diff = p.caducidad.difference(now).inDays;
  final esRemate = tipo == MermasTipo.remate;

  final estado = esRemate
      ? 'Próximo remate (0–3 días antes de caducar)'
      : 'Caducado (fuera de fecha)';

  final recomendacion = esRemate
      ? 'Aplicar remate interno, oferta o promoción para desplazar inventario.'
      : 'Registrar merma o gestionar devolución con proveedor.';

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                p.nombre,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Código: ${p.codigo}',
                style: const TextStyle(fontSize: 13),
              ),
              if (p.categoria.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'Categoría: ${p.categoria}',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Caducidad: ${_formatDate(p.caducidad)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Stock: ${p.stock}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Estado: $estado\nDiferencia de días respecto a hoy: $diff',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Recomendación operativa',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                recomendacion,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}

// ====== Compartir usando share_plus ====== //

String _buildResumenTexto(
  List<Product> remate,
  List<Product> caducados,
) {
  final buffer = StringBuffer()
    ..writeln('Resumen CADI - Mermas y remates')
    ..writeln('');

  buffer.writeln('Próximo remate: ${remate.length} producto(s)');
  for (final p in remate) {
    buffer.writeln(
        '- ${p.nombre} (${p.codigo}) | Stock: ${p.stock} | Cadu: ${_formatDate(p.caducidad)}');
  }
  buffer.writeln('');

  buffer.writeln('Caducados (merma): ${caducados.length} producto(s)');
  for (final p in caducados) {
    buffer.writeln(
        '- ${p.nombre} (${p.codigo}) | Stock: ${p.stock} | Cadu: ${_formatDate(p.caducidad)}');
  }

  return buffer.toString();
}

Future<void> _shareTexto(BuildContext context, String text) async {
  await Share.share(
    text,
    subject: 'Resumen CADI - Mermas y remates',
  );
}