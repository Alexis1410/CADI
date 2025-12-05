import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class CambiosFisicosPage extends StatefulWidget {
  const CambiosFisicosPage({super.key});

  @override
  State<CambiosFisicosPage> createState() => _CambiosFisicosPageState();
}

class _CambiosFisicosPageState extends State<CambiosFisicosPage> {
  final _formKey = GlobalKey<FormState>();

  final _productoCtrl = TextEditingController();
  final _cantidadCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();

  bool _guardando = false;

  AppUser? _currentUser;
  bool _loadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  @override
  void dispose() {
    _productoCtrl.dispose();
    _cantidadCtrl.dispose();
    _motivoCtrl.dispose();
    super.dispose();
  }

  // ----------------------- PERMISOS -----------------------------------------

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
    return u.canAuthorize || u.role == 'admin' || u.role == 'supervisor';
  }

  // -------------------- REGISTRO CAMBIO FISICO ------------------------------

  Future<void> _registrarCambio() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final firebase = FirebaseFirestore.instance;

      final producto = _productoCtrl.text.trim();
      final cantidad = int.parse(_cantidadCtrl.text.trim());
      final motivo = _motivoCtrl.text.trim();

      // Cambio físico
      final cambioRef = await firebase.collection('cambios_fisicos').add({
        'producto': producto,
        'cantidad': cantidad,
        'motivo': motivo,
        'estado': 'Registrado',
        'fecha': FieldValue.serverTimestamp(),
      });

      // Orden de devolución asociada
      await firebase.collection('devoluciones').add({
        'cambioId': cambioRef.id,
        'producto': producto,
        'cantidad': cantidad,
        'estado': 'Pendiente',
        'tipo': 'Generada por cambio físico',
        'fecha': FieldValue.serverTimestamp(),
      });

      // Recordatorio de seguimiento
      await firebase.collection('recordatorios_calendario').add({
        'titulo': 'Revisión cambio físico',
        'producto': producto,
        'descripcion': 'Seguimiento por cambio físico',
        'fecha': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 2)),
        ),
        'tipo': 'reorden',
      });

      _formKey.currentState!.reset();
      _productoCtrl.clear();
      _cantidadCtrl.clear();
      _motivoCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cambio físico registrado correctamente'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _guardando = false);
    }
  }

  // ------------------------ MARCAR PROCESADO --------------------------------

  Future<void> _marcarProcesado(String id) async {
    if (!_canAuthorize) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No tienes permisos para procesar cambios físicos.'),
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('cambios_fisicos')
          .doc(id)
          .update({
        'estado': 'Procesado',
        'procesadoPor': _currentUser?.name ?? 'Usuario autorizado',
        'procesadoPorId': _currentUser?.id ?? '',
        'fechaProcesado': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cambio físico marcado como procesado')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Color _estadoColor(String estado) {
    switch (estado) {
      case 'Registrado':
        return Colors.blue;
      case 'Procesado':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('cambios_fisicos')
        .orderBy('fecha', descending: true)
        .snapshots();

    return Scaffold(
  appBar: AppBar(
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cambios físicos'),
        const SizedBox(height: 2),
        if (_loadingUser)
          const Text(
            'Cargando usuario...',
            style: TextStyle(fontSize: 12),
          )
        else if (_currentUser == null)
          const Text(
            'Sesión sin datos de usuario',
            style: TextStyle(fontSize: 12),
          )
        else
          Text(
            '${_currentUser!.name} (${_currentUser!.role})',
            style: const TextStyle(fontSize: 12),
          ),
      ],
    ),
  ),
  // ... resto del body
      body: Column(
        children: [
          // ------------------- FORMULARIO ------------------------------------
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _productoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Producto',
                          prefixIcon: Icon(Icons.inventory_2),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Producto requerido'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cantidadCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad',
                          prefixIcon: Icon(Icons.numbers),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Cantidad requerida'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _motivoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Motivo',
                          prefixIcon: Icon(Icons.description),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Motivo requerido'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _guardando ? null : _registrarCambio,
                          icon: const Icon(Icons.save),
                          label: Text(
                            _guardando
                                ? 'Procesando...'
                                : 'Registrar cambio',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const Divider(),

          // --------------------- HISTORIAL -----------------------------------
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                return ListView(
                  children: snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final estado = data['estado'] ?? 'Registrado';

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(data['producto'] ?? ''),
                        subtitle: Text('Motivo: ${data['motivo'] ?? '-'}'),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text(estado),
                              backgroundColor: _estadoColor(estado),
                            ),
                            if (estado != 'Procesado' && _canAuthorize)
                              IconButton(
                                icon: const Icon(Icons.check_circle,
                                    color: Colors.green),
                                tooltip: 'Marcar como procesado',
                                onPressed: () => _marcarProcesado(doc.id),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
