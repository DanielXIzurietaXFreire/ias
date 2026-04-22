import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/user.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static UserModel? currentUser;

  static Future<UserModel> login(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;
      DocumentSnapshot doc = await _firestore.collection('Users').doc(uid).get();

      if (!doc.exists) {
        throw Exception("El perfil de usuario no existe en Firestore.");
      }

      final user = UserModel.fromMap(uid, doc.data() as Map<String, dynamic>);
      currentUser = user;

      // 🔥 Lógica de guardado automático de Token FCM
      await _checkAndUpdateFCMToken(uid, user.fcmToken);

      return user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception("Usuario no encontrado.");
      } else if (e.code == 'wrong-password') {
        throw Exception("Contraseña incorrecta.");
      }
      throw Exception(e.message ?? "Error de autenticación");
    }
  }

  // Función privada para gestionar el token de forma automática
  static Future<void> _checkAndUpdateFCMToken(String uid, String? existingToken) async {
    try {
      // Solo actuar si el campo fcmToken está vacío o es nulo
      if (existingToken == null || existingToken.isEmpty) {
        String? newToken = await FirebaseMessaging.instance.getToken();
        
        if (newToken != null && newToken.isNotEmpty) {
          await _firestore.collection('Users').doc(uid).update({
            'fcmToken': newToken,
          });
          print('✅ Token FCM guardado automáticamente en el perfil.');
        }
      } else {
        print('ℹ️ El usuario ya tiene un Token FCM registrado. Función omitida.');
      }
    } catch (e) {
      print('⚠️ Error al gestionar el Token FCM: $e');
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
    currentUser = null;
  }

  static Future<String> getUserNameByUid(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('Users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['name'] ?? 'Usuario Desconocido';
      }
      return 'Sistema';
    } catch (e) {
      return 'Desconocido';
    }
  }

  static Future<void> registerUserByAdmin({
    required String email,
    required String name,
  }) async {
    String secondaryAppName = 'SecondaryApp_${DateTime.now().millisecondsSinceEpoch}';
    FirebaseApp? secondaryApp;
    
    try {
      secondaryApp = await Firebase.initializeApp(
        name: secondaryAppName,
        options: Firebase.app().options,
      );

      FirebaseAuth secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      String tempPassword = "Temp${DateTime.now().millisecondsSinceEpoch}*";
      UserCredential result = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: tempPassword,
      );

      if (result.user != null) {
        String uid = result.user!.uid;

        await _firestore.collection('Users').doc(uid).set({
          'email': email,
          'name': name,
          'role': 'user',
          'fcmToken': '', // Iniciamos con campo vacío
          'createdAt': FieldValue.serverTimestamp(),
        });

        await Future.delayed(const Duration(seconds: 1));
        await _auth.sendPasswordResetEmail(email: email);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception("Este correo ya está registrado en el sistema.");
      }
      throw Exception("Error de seguridad: ${e.message}");
    } catch (e) {
      throw Exception("Error técnico al crear perfil: $e");
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  static Stream<List<UserModel>> getUsers() {
    return _firestore.collection('Users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  static Future<void> deleteUser(String uid) async {
    await _firestore.collection('Users').doc(uid).delete();
  }

  static Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      User? user = _auth.currentUser;
      if (user != null && user.email != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );

        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(newPassword);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
