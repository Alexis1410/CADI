import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = product.caducidad.difference(now).inDays;
    String estado;
    Color color;

    if (product.caducidad.isBefore(now)) {
      final dias = now.difference(product.caducidad).inDays;
      estado = 'Caducado hace $dias día(s)';
      color = Colors.red;
    } else if (diff <= 3) {
      estado = 'Vence en $diff día(s) (remate)';
      color = Colors.orange;
    } else {
      estado = 'Vence en $diff día(s)';
      color = Colors.green;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(product.nombre),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.nombre,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.categoria,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Código:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text(product.codigo),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'Stock:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text('${product.stock}'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'Fecha caducidad:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${product.caducidad.day}/${product.caducidad.month}/${product.caducidad.year}',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.circle, size: 12, color: color),
                    const SizedBox(width: 8),
                    Text(
                      estado,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Acciones sugeridas:',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  _accionesSugeridas(diff, product.caducidad.isBefore(now)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _accionesSugeridas(int diff, bool caducado) {
    if (caducado) {
      return 'Registrar merma, retirar de piso de venta y revisar políticas de devolución.';
    } else if (diff <= 3) {
      return 'Aplicar remate interno / oferta, reubicar a zonas de alta rotación.';
    } else {
      return 'Mantener en inventario, monitorear cercanía a caducidad.';
    }
  }
}