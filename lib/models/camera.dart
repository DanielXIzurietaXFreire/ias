import 'package:cloud_firestore/cloud_firestore.dart';

class CameraModel {
  final String id;
  final String name;
  final String location;
  final String ip;
  final String status; // "active" | "inactive"
  final String streamUrl;
  final DateTime? createdAt;

  CameraModel({
    required this.id,
    required this.name,
    required this.location,
    required this.ip,
    this.status = "active",
    required this.streamUrl,
    this.createdAt,
  });

  factory CameraModel.fromMap(String id, Map<String, dynamic> map) {
    return CameraModel(
      id: id,
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      ip: map['ip'] ?? '',
      status: map['status'] ?? 'active',
      streamUrl: map['streamUrl'] ?? '',
      createdAt: map['createdAt'] != null ? (map['createdAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'ip': ip,
      'status': status,
      'streamUrl': streamUrl,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
