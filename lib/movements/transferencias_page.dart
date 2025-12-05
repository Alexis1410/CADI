import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class TransferenciasPage extends StatefulWidget {
  const TransferenciasPage({super.key});

  @override
  State<TransferenciasPage> createState() => _TransferenciasPageState();
}

class _TransferenciasPageState extends State<TransferenciasPage> {
  final _formKey = GlobalKey<FormState>();
  final _productoCtrl = TextEditingController();
  final _cantidadCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();

  String _origen = 'Cocina';
  String _destino = 'Panadería';
  String _estadoLogistico = 'Disponible';
  bool _guardando = false;

  final areas = ['Cocina', 'Panadería', 'Mermas', 'Recibo'];

  /// Usuario logueado en la app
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

  // ---------------------------------------------------------------------------
  //  PERMISOS
  // ---------------------------------------------------------------------------

  Future<void> _loadCurrentUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loadingUser = false);
      return;
    }

    final repo = UserRepository();

    // Escuchamos el doc del usuario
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
    // Regla de negocio: admin, supervisor o alguien con flag canAuthorize
    return u.canAuthorize || u.role == 'admin' || u.role == 'supervisor';
  }

  // ---------------------------------------------------------------------------
  //  REGISTRO DE TRANSFERENCIA
  // ---------------------------------------------------------------------------

  Future<void> _registrarTransferencia() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final folio = 'TR-${DateTime.now().millisecondsSinceEpoch}';

      await FirebaseFirestore.instance.collection('transferencias').add({
        'folio': folio,
        'producto': _productoCtrl.text.trim(),
        'cantidad': int.parse(_cantidadCtrl.text),
        'origen': _origen,
        'destino': _destino,
        'motivo': _motivoCtrl.text.trim(),
        'estado_logistico': _estadoLogistico,
        'aprobacion': 'Pendiente',
        'aprobadoPor': '',
        'aprobadorId': '',
        'fecha': FieldValue.serverTimestamp(),
      });

      _formKey.currentState!.reset();
      _productoCtrl.clear();
      _cantidadCtrl.clear();
      _motivoCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transferencia registrada')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _guardando = false);
    }
  }

  // ---------------------------------------------------------------------------
  //  APROBAR TRANSFERENCIA (SÓLO AUTORIZADOS)
  // ---------------------------------------------------------------------------

  Future<void> _aprobarTransferencia(String id) async {
    if (!_canAuthorize) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('No tienes permisos para autorizar transferencias.'),
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('transferencias')
          .doc(id)
          .update({
        'aprobacion': 'Aprobada',
        'aprobadoPor': _currentUser?.name ?? 'Usuario autorizado',
        'aprobadorId': _currentUser?.id ?? '',
        'estado_logistico': 'En tránsito',
        'fechaAprobacion': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transferencia aprobada')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al aprobar: $e')),
      );
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'Disponible':
        return Colors.green;
      case 'En tránsito':
        return Colors.orange;
      case 'Entregado':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _colorAprobacion(String estado) {
    switch (estado) {
      case 'Aprobada':
        return Colors.green;
      case 'Rechazada':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('transferencias')
        .orderBy('fecha', descending: true)
        .snapshots();

    return Scaffold(
  appBar: AppBar(
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Transferencias CADI'),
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
      body: Column(
        children: [
          // --------------------- FORMULARIO NUEVA TRANSFERENCIA ----------------
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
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
                          prefixIcon: Icon(Icons.inventory),
                        ),
                        validator: (v) =>
                            v!.isEmpty ? 'Producto requerido' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _cantidadCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad',
                          prefixIcon: Icon(Icons.numbers),
                        ),
                        validator: (v) =>
                            v!.isEmpty ? 'Cantidad requerida' : null,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField(
                        value: _origen,
                        items: areas
                            .map(
                              (a) =>
                                  DropdownMenuItem(value: a, child: Text(a)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _origen = v);
                        },
                        decoration: const InputDecoration(labelText: 'Origen'),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField(
                        value: _destino,
                        items: areas
                            .map(
                              (a) =>
                                  DropdownMenuItem(value: a, child: Text(a)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _destino = v);
                        },
                        decoration: const InputDecoration(labelText: 'Destino'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _motivoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Motivo',
                          prefixIcon: Icon(Icons.description),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _guardando ? null : _registrarTransferencia,
                          icon: const Icon(Icons.send),
                          label: const Text('Registrar transferencia'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const Divider(),

          // -------------------------- HISTORIAL --------------------------------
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

                    final estadoLog = (data['estado_logistico'] ?? '') as String;
                    final aprobacion = (data['aprobacion'] ?? '') as String;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(data['producto'] ?? ''),
                        subtitle: Text(
                          '${data['origen']} ➜ ${data['destino']}\n'
                          'Folio: ${data['folio'] ?? '-'}',
                        ),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 6,
                          children: [
                            Chip(
                              label: Text(estadoLog),
                              backgroundColor: _colorEstado(estadoLog),
                            ),
                            Chip(
                              label: Text(aprobacion),
                              backgroundColor: _colorAprobacion(aprobacion),
                            ),
                            if (aprobacion == 'Pendiente' && _canAuthorize)
                              IconButton(
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                tooltip: 'Aprobar transferencia',
                                onPressed: () =>
                                    _aprobarTransferencia(doc.id),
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