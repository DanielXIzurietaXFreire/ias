import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class EventService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream para obtener eventos en tiempo real
  static Stream<List<EventModel>> getEventsStream() {
    return _firestore
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return EventModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // Stream para obtener el conteo de eventos pendientes
  static Stream<int> getPendingEventsCountStream() {
    return _firestore
        .collection('events')
        .where('status', isEqualTo: 'Pendiente')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Actualizar el estado de un evento
  static Future<void> updateEventStatus(String eventId, String newStatus, String userId) async {
    await _firestore.collection('events').doc(eventId).update({
      'status': newStatus,
      'reviewedBy': userId,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  // Marcar evento como revisado (Mantenido por compatibilidad)
  static Future<void> markAsReviewed(String eventId, String userId) async {
    await updateEventStatus(eventId, 'Confirmado', userId);
  }
}
