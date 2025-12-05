import 'package:flutter/material.dart';
import '../models/product.dart';
import '../repositories/inventory_repository.dart';
import 'inventory_page.dart';

class ProductFromScanScreen extends StatefulWidget {
  final String scannedCode;
  const ProductFromScanScreen({super.key, required this.scannedCode});

  @override
  State<ProductFromScanScreen> createState() => _ProductFromScanScreenState();
}

class _ProductFromScanScreenState extends State<ProductFromScanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _categoriaCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '1');
  DateTime _caducidad = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _categoriaCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDate: _caducidad,
    );
    if (picked != null) {
      setState(() {
        _caducidad = picked;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final repo = InventoryRepository();
    final p = Product(
      codigo: widget.scannedCode,
      nombre: _nombreCtrl.text.trim().isEmpty
          ? 'Producto sin nombre'
          : _nombreCtrl.text.trim(),
      categoria: _categoriaCtrl.text.trim().isEmpty
          ? 'Sin categoría'
          : _categoriaCtrl.text.trim(),
      stock: int.tryParse(_stockCtrl.text.trim()) ?? 1,
      caducidad: _caducidad,
    );

    repo.upsert(p);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const InventoryPage()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.scannedCode;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar producto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'Código escaneado:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                code,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoriaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock',
                ),
                validator: (v) =>
                    (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Cantidad inválida',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Caducidad: '
                    '${_caducidad.day.toString().padLeft(2, '0')}/'
                    '${_caducidad.month.toString().padLeft(2, '0')}/'
                    '${_caducidad.year}',
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text('Cambiar fecha'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Guardar en inventario'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}