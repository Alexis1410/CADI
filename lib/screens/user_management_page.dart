import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _role = 'empleado';
  String _area = 'Cocina';
  bool _active = true;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  /// ALTA: crea usuario en Auth + Firestore
  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final email = _emailCtrl.text.trim();
      final name = _nameCtrl.text.trim();

      const tempPassword = '123456'; // puedes cambiarla

      // 1) Crear usuario en Firebase Auth
      final cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: tempPassword,
      );

      final uid = cred.user!.uid;

      // 2) Guardar en Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'role': _role,
        'area': _area,
        'active': _active,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _nameCtrl.clear();
      _emailCtrl.clear();
      _role = 'empleado';
      _area = 'Cocina';
      _active = true;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuario creado. Contraseña temporal: 123456'),
        ),
      );
      setState(() {});
    } on FirebaseAuthException catch (e) {
      String msg = 'Error al crear usuario [${e.code}]';

      if (e.code == 'email-already-in-use') {
        msg = 'Ese correo ya tiene una cuenta.';
      } else if (e.code == 'invalid-email') {
        msg = 'Correo inválido.';
      } else if (e.code == 'weak-password') {
        msg = 'Contraseña muy débil.';
      } else if (e.code == 'operation-not-allowed') {
        msg =
            'Habilita el método Email/Password en Firebase Auth para crear usuarios.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  /// STREAM de usuarios
  Stream<QuerySnapshot<Map<String, dynamic>>> _usersStream() {
    return FirebaseFirestore.instance
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// BAJA lógica: marcar activo/inactivo
  Future<void> _toggleActive(String uid, bool current) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({'active': !current});
  }

  /// EDICIÓN: actualizar rol / área
  Future<void> _updateUser(
    String uid, {
    required String name,
    required String email,
    required String role,
    required String area,
    required bool active,
  }) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'name': name,
      'email': email,
      'role': role,
      'area': area,
      'active': active,
    });
  }

  /// EDITAR en bottom sheet
  void _showEditSheet(Map<String, dynamic> data) {
    final uid = data['uid'] as String;
    final nameCtrl = TextEditingController(text: data['name'] ?? '');
    final emailCtrl = TextEditingController(text: data['email'] ?? '');
    String role = (data['role'] ?? 'empleado') as String;
    String area = (data['area'] ?? 'Cocina') as String;
    bool active = (data['active'] ?? true) as bool;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Editar usuario',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Correo',
                    prefixIcon: Icon(Icons.email),
                  ),
                  readOnly:
                      true, // normalmente no conviene cambiar el correo aquí
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: role,
                        decoration: const InputDecoration(labelText: 'Rol'),
                        items: const [
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('Administrador'),
                          ),
                          DropdownMenuItem(
                            value: 'supervisor',
                            child: Text('Supervisor'),
                          ),
                          DropdownMenuItem(
                            value: 'empleado',
                            child: Text('Empleado'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            role = value;
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: area,
                        decoration: const InputDecoration(labelText: 'Área'),
                        items: const [
                          DropdownMenuItem(
                            value: 'Cocina',
                            child: Text('Cocina'),
                          ),
                          DropdownMenuItem(
                            value: 'Panadería',
                            child: Text('Panadería'),
                          ),
                          DropdownMenuItem(
                            value: 'Mermas',
                            child: Text('Mermas'),
                          ),
                          DropdownMenuItem(
                            value: 'Recibo',
                            child: Text('Recibo'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            area = value;
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Usuario activo'),
                  value: active,
                  onChanged: (v) {
                    active = v;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          // Baja lógica: dejar inactivo
                          await _updateUser(
                            uid,
                            name: nameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            role: role,
                            area: area,
                            active: false,
                          );
                          if (mounted) Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.block),
                        label: const Text('Dar de baja'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await _updateUser(
                            uid,
                            name: nameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            role: role,
                            area: area,
                            active: active,
                          );
                          if (mounted) Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.save),
                        label: const Text('Guardar cambios'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios CADI (panel web)'),
      ),
      body: Column(
        children: [
          // FORMULARIO DE ALTA
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el nombre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Correo',
                          prefixIcon: Icon(Icons.email),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el correo';
                          }
                          if (!value.contains('@')) {
                            return 'Correo no válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: 'Rol',
                              ),
                              value: _role,
                              items: const [
                                DropdownMenuItem(
                                  value: 'admin',
                                  child: Text('Administrador'),
                                ),
                                DropdownMenuItem(
                                  value: 'supervisor',
                                  child: Text('Supervisor'),
                                ),
                                DropdownMenuItem(
                                  value: 'empleado',
                                  child: Text('Empleado'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _role = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: 'Área',
                              ),
                              value: _area,
                              items: const [
                                DropdownMenuItem(
                                  value: 'Cocina',
                                  child: Text('Cocina'),
                                ),
                                DropdownMenuItem(
                                  value: 'Panadería',
                                  child: Text('Panadería'),
                                ),
                                DropdownMenuItem(
                                  value: 'Mermas',
                                  child: Text('Mermas'),
                                ),
                                DropdownMenuItem(
                                  value: 'Recibo',
                                  child: Text('Recibo'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _area = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text('Usuario activo'),
                        value: _active,
                        onChanged: (v) {
                          setState(() => _active = v);
                        },
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _saveUser,
                          icon: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: Text(
                            _saving ? 'Guardando...' : 'Guardar usuario',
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

          // LISTA DE USUARIOS
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _usersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error al cargar usuarios: ${snapshot.error}'),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No hay usuarios registrados.'),
                  );
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final name = data['name'] ?? '';
                    final email = data['email'] ?? '';
                    final role = data['role'] ?? 'empleado';
                    final area = data['area'] ?? 'N/A';
                    final active = data['active'] ?? true;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            active ? Colors.green[100] : Colors.red[100],
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(name),
                      subtitle: Text(
                        '$email\nRol: $role · Área: $area',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: Icon(
                          active ? Icons.check_circle : Icons.cancel,
                          color: active ? Colors.green : Colors.red,
                        ),
                        onPressed: () => _toggleActive(data['uid'], active),
                        tooltip: active
                            ? 'Marcar como inactivo'
                            : 'Marcar como activo',
                      ),
                      onTap: () => _showEditSheet(data),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}