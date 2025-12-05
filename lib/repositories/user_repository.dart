import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class UserRepository {
  final _usersRef = FirebaseFirestore.instance.collection('users');

  /// Crear usuario en Firestore (normalmente lo harás desde el panel web)
  Future<void> createUser({
    required String name,
    required String email,
    required String role,
    required String area,
    bool active = true,
    bool canAuthorize = false, // 🔑 nuevo parámetro
  }) async {
    final doc = _usersRef.doc(); // ID autogenerado

    final user = AppUser(
      id: doc.id,
      name: name,
      email: email,
      role: role,
      area: area,
      active: active,
      canAuthorize: canAuthorize,
    );

    await doc.set(user.toMap());
  }

  /// Escucha todos los usuarios (para paneles, listas, etc.)
  Stream<List<AppUser>> watchUsers() {
    return _usersRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AppUser.fromDoc(doc)).toList();
    });
  }

  /// Obtener un usuario concreto por ID
  Future<AppUser?> getUserById(String id) async {
    final doc = await _usersRef.doc(id).get();
    if (!doc.exists) return null;
    return AppUser.fromDoc(doc);
  }

  /// Escuchar cambios de un usuario concreto (útil para el usuario logueado)
  Stream<AppUser?> watchUserById(String id) {
    return _usersRef.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromDoc(doc);
    });
  }
}