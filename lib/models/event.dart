import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String cameraId;
  final String cameraName;
  final String description;
  final String location;
  final String imageUrl;
  final String priority; // "Alta" | "Media" | "Baja"
  final String status;   // "Pendiente" | "Confirmado" | "Falso"
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.cameraId,
    required this.cameraName,
    required this.description,
    required this.location,
    required this.imageUrl,
    required this.priority,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> data) {
    return EventModel(
      id: id,
      cameraId: data['cameraId'] ?? '',
      cameraName: data['cameraName'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      priority: data['priority'] ?? 'Media',
      status: data['status'] ?? 'Pendiente',
      reviewedBy: data['reviewedBy'],
      reviewedAt: data['reviewedAt'] != null ? (data['reviewedAt'] as Timestamp).toDate() : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cameraId': cameraId,
      'cameraName': cameraName,
      'description': description,
      'location': location,
      'imageUrl': imageUrl,
      'priority': priority,
      'status': status,
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
