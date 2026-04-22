import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String id;
  final String eventId;
  final String message;
  final String priority; // "Alta" | "Crítica"
  final List<String> readBy;
  final DateTime createdAt;

  AlertModel({
    required this.id,
    required this.eventId,
    required this.message,
    required this.priority,
    required this.readBy,
    required this.createdAt,
  });

  factory AlertModel.fromMap(String id, Map<String, dynamic> data) {
    return AlertModel(
      id: id,
      eventId: data['eventId'] ?? '',
      message: data['message'] ?? '',
      priority: data['priority'] ?? 'Alta',
      readBy: List<String>.from(data['readBy'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'message': message,
      'priority': priority,
      'readBy': readBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
