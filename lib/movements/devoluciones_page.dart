import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class DevolucionesPage extends StatefulWidget {
  const DevolucionesPage({super.key});

  @override
  State<DevolucionesPage> createState() => _DevolucionesPageState();
}

class _DevolucionesPageState extends State<DevolucionesPage> {
  AppUser? _currentUser;
  bool _loadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loadingUser = false);
      return;
    }

    final repo = UserRepository();
    repo.watchUserById(uid).listen((user) {
      setState(() {
        _currentUser = user;
        _loadingUser = false;
      });
    });
  }

  bool get _canAuthorize {
    final u = _currentUser;
    if (u == null) return false;
    // Reglas: admin / supervisor / flag canAuthorize
    return u.canAuthorize || u.role == 'admin' || u.role == 'supervisor';
  }

  Future<void> _cambiarEstado(
    String id,
    String nuevoEstado,
  ) async {
    if (!_canAuthorize) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('No tienes permisos para autorizar o cerrar devoluciones.'),
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('devoluciones')
          .doc(id)
          .update({
        'estado': nuevoEstado,
        'actualizadoPor': _currentUser?.name ?? 'Usuario autorizado',
        'actualizadoPorId': _currentUser?.id ?? '',
        'fechaActualizacion': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Devolución marcada como $nuevoEstado')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar: $e')),
      );
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'Pendiente':
        return Colors.orange.shade100;
      case 'Autorizada':
        return Colors.blue.shade100;
      case 'Rechazada':
        return Colors.red.shade100;
      case 'Cerrada':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    final devolucionesStream = FirebaseFirestore.instance
        .collection('devoluciones')
        .orderBy('fecha', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Órdenes de Devolución'),
            if (_loadingUser)
              const Text(
                'Cargando usuario...',
                style: TextStyle(fontSize: 12),
              )
            else if (_currentUser != null)
              Text(
                '${_currentUser!.name} (${_currentUser!.role})',
                style: const TextStyle(fontSize: 12),
              )
            else
              const Text(
                'Sesión sin datos de usuario',
                style: TextStyle(fontSize: 12),
              ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: devolucionesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text('No hay devoluciones registradas'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final producto = data['producto'] ?? 'Producto';
              final cantidad = data['cantidad'] ?? 0;
              final estado = (data['estado'] ?? 'Pendiente') as String;
              final tipo = data['tipo'] ?? 'N/A';

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
                child: ListTile(
                  leading: const Icon(Icons.assignment_return),
                  title: Text(producto),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cantidad: $cantidad'),
                      Text('Tipo: $tipo'),
                      if (data['cambioId'] != null &&
                          (data['cambioId'] as String).isNotEmpty)
                        Text('Cambio físico: ${data['cambioId']}'),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      Chip(
                        label: Text(estado),
                        backgroundColor: _colorEstado(estado),
                      ),
                      if (estado == 'Pendiente' && _canAuthorize) ...[
                        IconButton(
                          tooltip: 'Autorizar devolución',
                          icon: const Icon(Icons.check_circle,
                              color: Colors.blue),
                          onPressed: () =>
                              _cambiarEstado(doc.id, 'Autorizada'),
                        ),
                        IconButton(
                          tooltip: 'Rechazar devolución',
                          icon:
                              const Icon(Icons.cancel, color: Colors.redAccent),
                          onPressed: () =>
                              _cambiarEstado(doc.id, 'Rechazada'),
                        ),
                      ] else if (estado == 'Autorizada' && _canAuthorize)
                        IconButton(
                          tooltip: 'Marcar como cerrada',
                          icon: const Icon(Icons.done_all,
                              color: Colors.green),
                          onPressed: () =>
                              _cambiarEstado(doc.id, 'Cerrada'),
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