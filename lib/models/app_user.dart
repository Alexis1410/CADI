import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String role;        // admin, gerente, supervisor, empleado
  final String area;
  final bool active;
  final bool canAuthorize;  // 🔑 nuevo: puede aprobar o no

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.area,
    required this.active,
    required this.canAuthorize,
  });

  /// Para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'area': area,
      'active': active,
      'canAuthorize': canAuthorize,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Construir usuario desde Firestore
  factory AppUser.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return AppUser(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'empleado',
      area: data['area'] ?? '',
      active: data['active'] ?? true,
      canAuthorize: data['canAuthorize'] ?? false,
    );
  }

  /// Métodos útiles para la app
  bool get esGerente => role == 'gerente' || role == 'admin';
  bool get puedeAutorizar => canAuthorize && active;
}