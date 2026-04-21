import 'package:flutter/material.dart';
import '../models/camera.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/camera_service.dart';
import 'camera_detail_screen.dart';

class CamerasScreen extends StatefulWidget {
  const CamerasScreen({super.key});

  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _ipController = TextEditingController();
  final _streamUrlController = TextEditingController();
  bool _isSaving = false;

  void _showAddCameraModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: const BorderSide(color: Color(0xFFD32F2F), width: 1),
          ),
          title: const Row(
            children: [
              Icon(Icons.add_a_photo_rounded, color: Color(0xFFD32F2F)),
              SizedBox(width: 12),
              Text('NUEVA CÁMARA', style: TextStyle(color: Color(0xFF212121), fontWeight: FontWeight.w900, fontSize: 18)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildModalTextField(_nameController, 'Nombre (Ej: Pasillo A)', Icons.videocam_outlined),
                const SizedBox(height: 12),
                _buildModalTextField(_locationController, 'Ubicación (Ej: Planta Baja)', Icons.location_on_outlined),
                const SizedBox(height: 12),
                _buildModalTextField(_ipController, 'Dirección IP', Icons.lan_outlined),
                const SizedBox(height: 12),
                _buildModalTextField(_streamUrlController, 'URL de Stream (RTSP/HTTP)', Icons.link_rounded),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: _isSaving ? null : () => Navigator.pop(context),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: _isSaving ? null : () async {
                if (_nameController.text.isEmpty || _locationController.text.isEmpty) return;
                
                setModalState(() => _isSaving = true);
                
                try {
                  await CameraService.addCamera(
                    name: _nameController.text,
                    location: _locationController.text,
                    ip: _ipController.text,
                    streamUrl: _streamUrlController.text,
                  );
                  
                  if (mounted) {
                    Navigator.pop(context);
                    _clearControllers();
                    _showSuccessSnackBar('Cámara registrada en el sistema');
                  }
                } catch (e) {
                  _showErrorSnackBar('Error al registrar cámara');
                } finally {
                  setModalState(() => _isSaving = false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSaving 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('GUARDAR', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _clearControllers() {
    _nameController.clear();
    _locationController.clear();
    _ipController.clear();
    _streamUrlController.clear();
  }

  Widget _buildModalTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Color(0xFF212121)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(icon, color: const Color(0xFFD32F2F), size: 20),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFD32F2F))),
      ),
    );
  }

  void _confirmDelete(CameraModel camera) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFD32F2F), width: 0.5)),
        title: const Text('Eliminar cámara', style: TextStyle(color: Color(0xFF212121), fontWeight: FontWeight.bold)),
        content: Text('¿Desea desvincular la cámara ${camera.name} de la red?', style: const TextStyle(color: Colors.black87)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () async {
              await CameraService.deleteCamera(camera.id);
              if (mounted) Navigator.pop(context);
              _showSuccessSnackBar('Cámara eliminada');
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating),
    );
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuperAdmin = AuthService.currentUser?.role == UserRole.superadmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('MONITOREO DE RED', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Color(0xFF212121))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<CameraModel>>(
        stream: CameraService.getCamerasStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final cameras = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: cameras.length,
            itemBuilder: (context, index) {
              final camera = cameras[index];
              return _buildCameraCard(camera, isSuperAdmin);
            },
          );
        },
      ),
      floatingActionButton: isSuperAdmin
          ? FloatingActionButton.extended(
              onPressed: _showAddCameraModal,
              backgroundColor: const Color(0xFFD32F2F),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('AÑADIR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.videocam_off_outlined, size: 100, color: Colors.grey.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text(
            'NO HAY CÁMARAS CONFIGURADAS',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey.withOpacity(0.5),
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraCard(CameraModel camera, bool isSuperAdmin) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CameraDetailScreen(camera: camera),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: Colors.black,
                      child: Image.network(
                        'https://picsum.photos/seed/cam${camera.id}/400/300',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.videocam_off, color: Colors.white24),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(camera.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF212121)), overflow: TextOverflow.ellipsis),
                        Text(camera.location, style: const TextStyle(color: Colors.grey, fontSize: 11), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: camera.status == 'active' ? Colors.green : Colors.red,
                                boxShadow: [BoxShadow(color: (camera.status == 'active' ? Colors.green : Colors.red).withOpacity(0.5), blurRadius: 4, spreadRadius: 1)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              camera.status == 'active' ? 'EN LÍNEA' : 'OFFLINE',
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: camera.status == 'active' ? Colors.green : Colors.red),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
              if (isSuperAdmin)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _confirmDelete(camera),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.delete_outline, color: Colors.white, size: 18),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
