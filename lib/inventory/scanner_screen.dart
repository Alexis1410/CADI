import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../repositories/inventory_repository.dart';
import '../models/product.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _procesando = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) async {
    if (_procesando) return;

    final barcode = capture.barcodes.first;
    final code = barcode.rawValue;
    if (code == null || code.isEmpty) return;

    _procesando = true;

    final repo = InventoryRepository();
    final Product? producto = repo.findByCodigo(code);

    await _mostrarResultado(code, producto);

    _procesando = false;
  }

  Future<void> _mostrarResultado(String code, Product? producto) async {
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Código detectado'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Código: $code'),
              const SizedBox(height: 8),
              if (producto != null) ...[
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Stock: ${producto.stock}'),
                Text(
                    'Caducidad: ${producto.caducidad.toLocal().toString().split(' ').first}'),
              ] else
                const Text(
                  'Este código no está en el inventario.\n'
                  'Puedes agregarlo manualmente.',
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
            if (producto == null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _mostrarDialogoManual(codigoInicial: code);
                },
                child: const Text('Agregar manual'),
              ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarDialogoManual({String codigoInicial = ''}) async {
    final codigoCtrl = TextEditingController(text: codigoInicial);
    final nombreCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    DateTime? fechaCaducidad;

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Agregar producto manual'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: codigoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Código',
                      ),
                    ),
                    TextField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del producto',
                      ),
                    ),
                    TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fechaCaducidad == null
                                ? 'Selecciona fecha de caducidad'
                                : 'Caducidad: ${fechaCaducidad!.toLocal().toString().split(' ').first}',
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.calendar_month),
                          onPressed: () async {
                            final ahora = DateTime.now();
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: ahora,
                              firstDate:
                                  DateTime(ahora.year - 1, ahora.month, ahora.day),
                              lastDate:
                                  DateTime(ahora.year + 2, ahora.month, ahora.day),
                            );
                            if (picked != null) {
                              setStateDialog(() {
                                fechaCaducidad = picked;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (codigoCtrl.text.trim().isEmpty ||
                        nombreCtrl.text.trim().isEmpty ||
                        stockCtrl.text.trim().isEmpty ||
                        fechaCaducidad == null) {
                      return;
                    }

                    final repo = InventoryRepository();
                    repo.upsert(
                      Product(
                        codigo: codigoCtrl.text.trim(),
                        nombre: nombreCtrl.text.trim(),
                        categoria: 'Sin categoría',
                        stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                        caducidad: fechaCaducidad!,
                      ),
                    );

                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Producto agregado al inventario'),
                      ),
                    );
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _toggleTorch() {
    _controller.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final squareSize = size.width * 0.7;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear código'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Alinea el código dentro del recuadro para registrar la caducidad.',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Container(
              width: squareSize,
              height: squareSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.grey.shade400,
                  width: 3,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: MobileScanner(
                  controller: _controller,
                  onDetect: _onBarcodeDetected,
                ),
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _toggleTorch,
                    icon: const Icon(Icons.flashlight_on_outlined),
                    label: const Text('Linterna'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _mostrarDialogoManual(),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Agregar manual'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}