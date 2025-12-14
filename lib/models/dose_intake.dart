import 'package:cloud_firestore/cloud_firestore.dart';

class DoseIntake {
  final String id;
  final String userId;
  final String medicationId;
  final String medicationName;
  final String dosage;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final bool isTaken;
  final String status; // "pending", "completed", "skipped", "missed"
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DoseIntake({
    required this.id,
    required this.userId,
    required this.medicationId,
    required this.medicationName,
    required this.dosage,
    required this.scheduledTime,
    this.takenTime,
    required this.isTaken,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert DoseIntake to JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'medicationId': medicationId,
      'medicationName': medicationName,
      'dosage': dosage,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'takenTime': takenTime != null ? Timestamp.fromDate(takenTime!) : null,
      'isTaken': isTaken,
      'status': status,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create DoseIntake from Firestore document
  factory DoseIntake.fromMap(Map<String, dynamic> map) {
    return DoseIntake(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      medicationId: map['medicationId'] ?? '',
      medicationName: map['medicationName'] ?? '',
      dosage: map['dosage'] ?? '',
      scheduledTime: (map['scheduledTime'] as Timestamp).toDate(),
      takenTime: map['takenTime'] != null ? (map['takenTime'] as Timestamp).toDate() : null,
      isTaken: map['isTaken'] ?? false,
      status: map['status'] ?? 'pending',
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Create a copy of DoseIntake with modified fields
  DoseIntake copyWith({
    String? id,
    String? userId,
    String? medicationId,
    String? medicationName,
    String? dosage,
    DateTime? scheduledTime,
    DateTime? takenTime,
    bool? isTaken,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoseIntake(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      medicationId: medicationId ?? this.medicationId,
      medicationName: medicationName ?? this.medicationName,
      dosage: dosage ?? this.dosage,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      takenTime: takenTime ?? this.takenTime,
      isTaken: isTaken ?? this.isTaken,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'DoseIntake(id: $id, medicationName: $medicationName, status: $status, isTaken: $isTaken)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoseIntake &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId;

  @override
  int get hashCode => id.hashCode ^ userId.hashCode;
}
