import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  /// Usamos el código de barras como ID lógico del producto.
  final String codigo;
  final String nombre;
  final String categoria;
  final int stock;
  final DateTime caducidad;

  Product({
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.stock,
    required this.caducidad,
  });

  /// Para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'codigo': codigo,
      'nombre': nombre,
      'categoria': categoria,
      'stock': stock,
      'caducidad': Timestamp.fromDate(caducidad),
    };
  }

  /// Para leer desde Firestore (DocumentSnapshot genérico)
  factory Product.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Product(
      codigo: data['codigo'] as String? ?? doc.id,
      nombre: data['nombre'] as String? ?? 'Sin nombre',
      categoria: data['categoria'] as String? ?? 'General',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      caducidad: (data['caducidad'] as Timestamp).toDate(),
    );
  }
}