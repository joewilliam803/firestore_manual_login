class AppUser {
  final String id;       // Firestore doc id
  final String name;
  final String email;
  final String phone;
  final String password; // plain or hashed (for demo)

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      password: data['password'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    };
  }
}
