import 'package:flutter/material.dart';
import '../models/product.dart';
import '../repositories/inventory_repository.dart';

class ProductFormScreen extends StatefulWidget {
  final Product initialProduct;
  final bool editableCode; // <- NUEVO

  const ProductFormScreen({
    super.key,
    required this.initialProduct,
    this.editableCode = false, // por defecto como antes
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _categoriaCtrl;
  late TextEditingController _stockCtrl;
  TextEditingController? _codigoCtrl; // <- solo si editable
  late DateTime _caducidad;

  final _repo = InventoryRepository();

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.initialProduct.nombre);
    _categoriaCtrl =
        TextEditingController(text: widget.initialProduct.categoria);
    _stockCtrl =
        TextEditingController(text: widget.initialProduct.stock.toString());
    _caducidad = widget.initialProduct.caducidad;

    if (widget.editableCode) {
      _codigoCtrl =
          TextEditingController(text: widget.initialProduct.codigo);
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _categoriaCtrl.dispose();
    _stockCtrl.dispose();
    _codigoCtrl?.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _caducidad,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _caducidad = picked;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final codigo = widget.editableCode
        ? _codigoCtrl!.text.trim()
        : widget.initialProduct.codigo;

    final updated = Product(
      codigo: codigo,
      nombre: _nombreCtrl.text.trim().isEmpty
          ? 'Sin nombre'
          : _nombreCtrl.text.trim(),
      categoria: _categoriaCtrl.text.trim().isEmpty
          ? 'General'
          : _categoriaCtrl.text.trim(),
      stock: int.tryParse(_stockCtrl.text.trim()) ??
          widget.initialProduct.stock,
      caducidad: _caducidad,
    );

    _repo.upsert(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto guardado en inventario')),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final codigo = widget.initialProduct.codigo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Producto'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Datos del producto',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ====== CÓDIGO DE BARRAS ======
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Código de barras:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (widget.editableCode)
                        TextFormField(
                          controller: _codigoCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Ingresa el código manualmente',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'El código no puede estar vacío';
                            }
                            return null;
                          },
                        )
                      else
                        SelectableText(
                          codigo,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      const SizedBox(height: 16),

                      // ====== RESTO DE CAMPOS ======
                      TextFormField(
                        controller: _nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del producto',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Ingresa un nombre';
                          }
                          return null;
                        },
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
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 0) {
                            return 'Stock inválido';
                          }
                          return null;
                        },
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
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          onPressed: _save,
                          child: const Text('Guardar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}