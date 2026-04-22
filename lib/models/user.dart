enum UserRole { superadmin, user }

class UserModel {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final String? fcmToken; // NUEVO CAMPO

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.fcmToken,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] == 'superadmin'
          ? UserRole.superadmin
          : UserRole.user,
      fcmToken: data['fcmToken'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role == UserRole.superadmin ? 'superadmin' : 'user',
      'fcmToken': fcmToken,
    };
  }
}
