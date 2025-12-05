import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RematesManagerPage extends StatelessWidget {
  const RematesManagerPage({super.key});

  Color _tagColor(String tag) {
    switch (tag) {
      case 'REMATE':
        return Colors.orange;
      case 'CRÍTICO':
        return Colors.red;
      case 'OK':
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final productosStream = FirebaseFirestore.instance
        .collection('productos')
        .orderBy('fechaCaducidad')
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gestor de remates'),
            SizedBox(height: 2),
            Text(
              'Productos con precio preferencial',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: productosStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar productos: ${snapshot.error}'),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay productos registrados.\n'
                'Cuando agregues productos con caducidad,\n'
                'aquí podrás ver cuáles aplicar a remate.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              final nombre = data['nombre'] ?? 'Producto';
              final diasRestantes = data['diasRestantes'] ?? 999;
              final precio = (data['precio'] ?? 0).toDouble();
              final precioRemate = (data['precioRemate'] ?? precio).toDouble();
              final enRemate = data['enRemate'] ?? false;

              String tag;
              if (diasRestantes < 0) {
                tag = 'CRÍTICO';
              } else if (diasRestantes <= 3) {
                tag = 'REMATE';
              } else {
                tag = 'OK';
              }

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _tagColor(tag).withOpacity(0.15),
                    child: Icon(
                      Icons.local_offer,
                      color: _tagColor(tag),
                    ),
                  ),
                  title: Text(
                    nombre,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Días para caducar: $diasRestantes'),
                      const SizedBox(height: 2),
                      Text('Precio normal: \$${precio.toStringAsFixed(2)}'),
                      if (enRemate)
                        Text(
                          'Precio remate: \$${precioRemate.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Chip(
                        label: Text(tag),
                        backgroundColor: _tagColor(tag).withOpacity(0.1),
                        labelStyle: TextStyle(
                          color: _tagColor(tag),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Switch(
                        value: enRemate,
                        onChanged: (value) {
                          docs[index].reference.update({
                            'enRemate': value,
                            if (value) 'precioRemate': precioRemate,
                          });
                        },
                        activeColor: Colors.orange,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}