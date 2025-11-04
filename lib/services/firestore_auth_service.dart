import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class FirestoreAuthService {
  final _users = FirebaseFirestore.instance.collection('users');

  /// Finds a user by email and compares password (plain or hashed).
  Future<AppUser?> loginWithEmailPassword({
    required String email,
    required String password,
    bool useHash = false,
  }) async {
    final query = await _users
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;

    final doc = query.docs.first;
    final data = doc.data();

    final storedPassword = data['password'] as String? ?? '';
    final matches = useHash ? _hash(password) == storedPassword : password == storedPassword;

    if (!matches) return null;

    return AppUser.fromMap(doc.id, data);
  }

  /// Helper to add a user manually from app (optional)
  Future<void> createUser(AppUser user) async {
    await _users.add(user.toMap());
  }

  // Simple demo hash (SHA-256) if you want to store hashed password
  static String _hash(String input) {
    // This version uses a simple Dart hash without crypto package to keep dependencies minimal
    // For real hashing, prefer a proper password hashing approach.
    return input.codeUnits.fold<int>(0, (p, c) => (p * 31 + c) & 0x7fffffff).toRadixString(16);
  }
}
