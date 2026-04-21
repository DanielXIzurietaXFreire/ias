enum UserRole { superadmin, user }

class UserModel {
  final String uid;
  final String email;
  final String name;
  final UserRole role;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      email: data['email'],
      name: data['name'],
      role: data['role'] == 'superadmin'
          ? UserRole.superadmin
          : UserRole.user,
    );
  }
}