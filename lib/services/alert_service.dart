import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/alert.dart';
import '../models/event.dart';

class AlertService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream de alertas en tiempo real
  static Stream<List<AlertModel>> getAlertsStream() {
    return _firestore
        .collection('alerts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AlertModel.fromMap(doc.id, doc.data())).toList();
    });
  }

  // Conteo de alertas no leídas por el usuario actual
  static Stream<int> getUnreadAlertsCountStream(String userId) {
    return _firestore
        .collection('alerts')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.where((doc) {
        List<dynamic> readBy = doc.data()['readBy'] ?? [];
        return !readBy.contains(userId);
      }).length;
    });
  }

  // Marcar alerta como leída
  static Future<void> markAsRead(String alertId, String userId) async {
    await _firestore.collection('alerts').doc(alertId).update({
      'readBy': FieldValue.arrayUnion([userId])
    });
  }

  // Obtener evento relacionado a una alerta
  static Future<EventModel?> getRelatedEvent(String eventId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('events').doc(eventId).get();
      if (doc.exists) {
        return EventModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print('Error al obtener evento relacionado: $e');
    }
    return null;
  }

  // Generar alerta automática si la prioridad es alta o crítica
  static Future<void> checkAndCreateAlert(EventModel event) async {
    String p = event.priority.toLowerCase();
    if (p == 'alta' || p == 'crítica' || p == 'critica') {
      await _firestore.collection('alerts').add({
        'eventId': event.id,
        'message': 'ALERTA: Se ha detectado un evento de prioridad ${event.priority} en ${event.location}',
        'priority': event.priority,
        'readBy': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
