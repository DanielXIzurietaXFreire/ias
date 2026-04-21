import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import 'login_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Center(
                child: Stack(
                  children: [
                    const CircleAvatar(
                      radius: 60,
                      backgroundColor: Color(0xFFD32F2F),
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 18,
                        child: Icon(Icons.edit, color: Colors.grey[700], size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(user?.email ?? 'Usuario', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(user?.role == UserRole.superadmin ? 'Super Administrador' : 'Operador de Seguridad', 
                   style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),
              
              _buildProfileOption(
                Icons.lock_outline, 
                'Cambiar Contraseña', 
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()))
              ),
              _buildProfileOption(Icons.security, 'Seguridad y Privacidad', () {}),
              _buildProfileOption(Icons.history, 'Historial de Actividad', () {}),
              _buildProfileOption(Icons.help_outline, 'Centro de Ayuda', () {}),
              
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: TextButton.icon(
                  onPressed: () {
                    AuthService.logout();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout, color: Color(0xFFD32F2F)),
                  label: const Text('Cerrar Sesión', 
                    style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF424242)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }
}
