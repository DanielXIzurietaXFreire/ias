import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/camera.dart';

class CameraService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream para obtener las cámaras en tiempo real de la colección 'cameras'
  static Stream<List<CameraModel>> getCamerasStream() {
    return _firestore.collection('cameras').orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CameraModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // Agregar una nueva cámara a Firestore
  static Future<void> addCamera({
    required String name,
    required String location,
    required String ip,
    required String streamUrl,
  }) async {
    await _firestore.collection('cameras').add({
      'name': name,
      'location': location,
      'ip': ip,
      'streamUrl': streamUrl,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Eliminar una cámara de Firestore
  static Future<void> deleteCamera(String id) async {
    await _firestore.collection('cameras').doc(id).delete();
  }
}
