import 'package:cloud_firestore/cloud_firestore.dart';

class Medication {
  final String id;
  final String userId;
  final String name;
  final String dosage; // e.g., "500mg", "2 tablets"
  final String type; // e.g., "tablet", "capsule", "liquid"
  final String frequency; // e.g., "daily", "twice daily", "every 6 hours"
  final List<String> scheduleTimes; // e.g., ["08:00", "20:00"]
  final String purpose; // e.g., "Pain relief", "Diabetes management"
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final List<String> sideEffects;
  final String prescribedBy;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int refillsRemaining;
  final DateTime? lastRefillDate;

  Medication({
    required this.id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.type,
    required this.frequency,
    required this.scheduleTimes,
    required this.purpose,
    required this.startDate,
    this.endDate,
    required this.isActive,
    required this.sideEffects,
    required this.prescribedBy,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.refillsRemaining,
    this.lastRefillDate,
  });

  // Convert Medication to JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      // Don't store 'id' in document - Firestore manages that as doc.id
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'type': type,
      'frequency': frequency,
      'scheduleTimes': scheduleTimes,
      'purpose': purpose,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'isActive': isActive,
      'sideEffects': sideEffects,
      'prescribedBy': prescribedBy,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'refillsRemaining': refillsRemaining,
      'lastRefillDate': lastRefillDate != null ? Timestamp.fromDate(lastRefillDate!) : null,
    };
  }

  // Create Medication from Firestore document
  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      type: map['type'] ?? '',
      frequency: map['frequency'] ?? '',
      scheduleTimes: List<String>.from(map['scheduleTimes'] ?? []),
      purpose: map['purpose'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: map['endDate'] != null ? (map['endDate'] as Timestamp).toDate() : null,
      isActive: map['isActive'] ?? true,
      sideEffects: List<String>.from(map['sideEffects'] ?? []),
      prescribedBy: map['prescribedBy'] ?? '',
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      refillsRemaining: map['refillsRemaining'] ?? 0,
      lastRefillDate: map['lastRefillDate'] != null ? (map['lastRefillDate'] as Timestamp).toDate() : null,
    );
  }

  // Create a copy of Medication with modified fields
  Medication copyWith({
    String? id,
    String? userId,
    String? name,
    String? dosage,
    String? type,
    String? frequency,
    List<String>? scheduleTimes,
    String? purpose,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    List<String>? sideEffects,
    String? prescribedBy,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? refillsRemaining,
    DateTime? lastRefillDate,
  }) {
    return Medication(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      scheduleTimes: scheduleTimes ?? this.scheduleTimes,
      purpose: purpose ?? this.purpose,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      sideEffects: sideEffects ?? this.sideEffects,
      prescribedBy: prescribedBy ?? this.prescribedBy,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      refillsRemaining: refillsRemaining ?? this.refillsRemaining,
      lastRefillDate: lastRefillDate ?? this.lastRefillDate,
    );
  }

  @override
  String toString() {
    return 'Medication(id: $id, name: $name, dosage: $dosage, frequency: $frequency)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Medication &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId;

  @override
  int get hashCode => id.hashCode ^ userId.hashCode;
}
