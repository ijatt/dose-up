import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dose_up/models/medication.dart';
import 'package:dose_up/models/dose_intake.dart';

class MedicationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get _userId => _auth.currentUser?.uid;

  // ==================== MEDICATION OPERATIONS ====================

  /// Add a new medication
  Future<Medication> addMedication({
    required String name,
    required String dosage,
    required String type,
    required String frequency,
    required List<String> scheduleTimes,
    required String purpose,
    required DateTime startDate,
    DateTime? endDate,
    required List<String> sideEffects,
    required String prescribedBy,
    String? notes,
    required int refillsRemaining,
  }) async {
    print('=== Adding Medication ===');
    print('Current user ID: $_userId');
    print('User authenticated: ${_auth.currentUser != null}');
    
    if (_userId == null) {
      throw Exception('User not authenticated. Please login first.');
    }

    try {
      final medicationRef = _firestore.collection('medications').doc();
      final now = DateTime.now();

      final medication = Medication(
        id: medicationRef.id,
        userId: _userId!,
        name: name,
        dosage: dosage,
        type: type,
        frequency: frequency,
        scheduleTimes: scheduleTimes,
        purpose: purpose,
        startDate: startDate,
        endDate: endDate,
        isActive: true,
        sideEffects: sideEffects,
        prescribedBy: prescribedBy,
        notes: notes,
        createdAt: now,
        updatedAt: now,
        refillsRemaining: refillsRemaining,
        lastRefillDate: null,
      );

      print('Medication to save: ${medication.toMap()}');

      // Save medication first
      await medicationRef.set(medication.toMap());
      print('Medication saved successfully with ID: ${medication.id}');
      
      // Create dose intake records for this medication
      try {
        await _createDoseIntakeSchedule(medication);
      } catch (e) {
        print('Warning: Failed to create dose intake schedule: $e');
        // Don't throw - medication is already saved
      }

      return medication;
    } catch (e) {
      print('Error adding medication: $e');
      print('Error type: ${e.runtimeType}');
      throw Exception('Failed to add medication: $e');
    }
  }

  /// Get all medications for current user
  Future<List<Medication>> getMedications() async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      print('=== Fetching Medications ===');
      print('Current userId: $_userId');
      
      final snapshot = await _firestore
          .collection('medications')
          .where('userId', isEqualTo: _userId!)
          .orderBy('startDate', descending: true)
          .get();

      print('Found ${snapshot.docs.length} medications');
      
      final medications = snapshot.docs.map((doc) {
        final data = doc.data();
        print('Document ID: ${doc.id}, Data ID: ${data['id']}, UserID: ${data['userId']}');
        // Use the document ID from Firestore, not the stored id field
        data['id'] = doc.id;
        return Medication.fromMap(data);
      }).toList();
      
      print('Returned ${medications.length} medications');
      return medications;
    } catch (e) {
      print('Error fetching medications: $e');
      throw Exception('Failed to fetch medications: $e');
    }
  }

  /// Get active medications only
  Future<List<Medication>> getActiveMedications() async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final snapshot = await _firestore
          .collection('medications')
          .where('userId', isEqualTo: _userId!)
          .where('isActive', isEqualTo: true)
          .orderBy('startDate', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Use the document ID from Firestore, not the stored id field
        data['id'] = doc.id;
        return Medication.fromMap(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch active medications: $e');
    }
  }

  /// Stream of medications (real-time updates)
  Stream<List<Medication>> getMedicationsStream() {
    if (_userId == null) {
      return Stream.error('User not authenticated');
    }

    return _firestore
        .collection('medications')
        .where('userId', isEqualTo: _userId!)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          // Use the document ID from Firestore, not the stored id field
          data['id'] = doc.id;
          return Medication.fromMap(data);
        }).toList());
  }

  /// Get a single medication by ID
  Future<Medication?> getMedicationById(String medicationId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('medications').doc(medicationId).get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      // Use the document ID from Firestore, not the stored id field
      data['id'] = doc.id;
      final medication = Medication.fromMap(data);

      // Verify ownership
      if (medication.userId != _userId!) throw Exception('Unauthorized access');

      return medication;
    } catch (e) {
      throw Exception('Failed to fetch medication: $e');
    }
  }

  /// Update medication
  Future<Medication> updateMedication({
    required String medicationId,
    String? name,
    String? dosage,
    String? type,
    String? frequency,
    List<String>? scheduleTimes,
    String? purpose,
    DateTime? endDate,
    bool? isActive,
    List<String>? sideEffects,
    String? prescribedBy,
    String? notes,
    int? refillsRemaining,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final docRef = _firestore.collection('medications').doc(medicationId);
      final doc = await docRef.get();

      if (!doc.exists) throw Exception('Medication not found');

      final data = doc.data()!;
      data['id'] = doc.id;
      final medication = Medication.fromMap(data);

      if (medication.userId != _userId!) throw Exception('Unauthorized access');

      final updatedMedication = medication.copyWith(
        name: name,
        dosage: dosage,
        type: type,
        frequency: frequency,
        scheduleTimes: scheduleTimes,
        purpose: purpose,
        endDate: endDate,
        isActive: isActive,
        sideEffects: sideEffects,
        prescribedBy: prescribedBy,
        notes: notes,
        refillsRemaining: refillsRemaining,
        updatedAt: DateTime.now(),
      );

      await docRef.update(updatedMedication.toMap());

      return updatedMedication;
    } catch (e) {
      throw Exception('Failed to update medication: $e');
    }
  }

  /// Delete medication
  Future<void> deleteMedication(String medicationId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('medications').doc(medicationId).get();

      if (!doc.exists) throw Exception('Medication not found');

      final data = doc.data()!;
      data['id'] = doc.id;
      final medication = Medication.fromMap(data);

      if (medication.userId != _userId!) throw Exception('Unauthorized access');

      // Delete associated dose intake records
      final doseSnapshot = await _firestore
          .collection('doseIntakes')
          .where('medicationId', isEqualTo: medicationId)
          .get();

      for (var doc in doseSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete medication
      await _firestore.collection('medications').doc(medicationId).delete();
    } catch (e) {
      throw Exception('Failed to delete medication: $e');
    }
  }

  /// Mark medication as inactive (soft delete)
  Future<void> deactivateMedication(String medicationId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('medications').doc(medicationId).get();

      if (!doc.exists) throw Exception('Medication not found');

      final data = doc.data()!;
      data['id'] = doc.id;
      final medication = Medication.fromMap(data);

      if (medication.userId != _userId!) throw Exception('Unauthorized access');

      await _firestore.collection('medications').doc(medicationId).update({
        'isActive': false,
        'endDate': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to deactivate medication: $e');
    }
  }

  /// Refill medication
  Future<void> refillMedication(String medicationId, int quantity) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('medications').doc(medicationId).get();

      if (!doc.exists) throw Exception('Medication not found');

      final data = doc.data()!;
      data['id'] = doc.id;
      final medication = Medication.fromMap(data);

      if (medication.userId != _userId!) throw Exception('Unauthorized access');

      await _firestore.collection('medications').doc(medicationId).update({
        'refillsRemaining': medication.refillsRemaining + quantity,
        'lastRefillDate': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to refill medication: $e');
    }
  }

  // ==================== DOSE INTAKE OPERATIONS ====================

  /// Create dose intake schedule for a medication
  Future<void> _createDoseIntakeSchedule(Medication medication) async {
    try {
      final now = DateTime.now();
      final startDate = medication.startDate;
      // Only create dose intakes for the next 30 days to avoid excessive database growth
      final endDate = medication.endDate ?? startDate.add(const Duration(days: 30));

      // Create dose intake records for each scheduled time for the next 30 days
      var currentDate = startDate;

      while (currentDate.isBefore(endDate)) {
        for (String time in medication.scheduleTimes) {
          final parts = time.split(':');
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);

          final scheduledTime = DateTime(
            currentDate.year,
            currentDate.month,
            currentDate.day,
            hour,
            minute,
          );

          // Only create if scheduled time is in the future
          if (scheduledTime.isAfter(now)) {
            final doseRef = _firestore.collection('doseIntakes').doc();

            final doseIntake = DoseIntake(
              id: doseRef.id,
              userId: _userId!,
              medicationId: medication.id,
              medicationName: medication.name,
              dosage: medication.dosage,
              scheduledTime: scheduledTime,
              isTaken: false,
              status: 'pending',
              createdAt: now,
              updatedAt: now,
            );

            await doseRef.set(doseIntake.toMap());
          }
        }

        currentDate = currentDate.add(const Duration(days: 1));
      }
    } catch (e) {
      throw Exception('Failed to create dose schedule: $e');
    }
  }

  /// Mark dose as taken
  Future<void> markDoseAsTaken(String doseIntakeId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('doseIntakes').doc(doseIntakeId).get();

      if (!doc.exists) throw Exception('Dose intake record not found');

      final doseIntake = DoseIntake.fromMap(doc.data()!);

      if (doseIntake.userId != _userId!) throw Exception('Unauthorized access');

      await _firestore.collection('doseIntakes').doc(doseIntakeId).update({
        'isTaken': true,
        'status': 'completed',
        'takenTime': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to mark dose as taken: $e');
    }
  }

  /// Mark dose as skipped
  Future<void> markDoseAsSkipped(String doseIntakeId, {String? reason}) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('doseIntakes').doc(doseIntakeId).get();

      if (!doc.exists) throw Exception('Dose intake record not found');

      final doseIntake = DoseIntake.fromMap(doc.data()!);

      if (doseIntake.userId != _userId!) throw Exception('Unauthorized access');

      await _firestore.collection('doseIntakes').doc(doseIntakeId).update({
        'isTaken': false,
        'status': 'skipped',
        'notes': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to mark dose as skipped: $e');
    }
  }

  /// Get today's doses
  Future<List<DoseIntake>> getTodaysDoses() async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final snapshot = await _firestore
          .collection('doseIntakes')
          .where('userId', isEqualTo: _userId!)
          .where('scheduledTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('scheduledTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .orderBy('scheduledTime')
          .get();

      return snapshot.docs.map((doc) => DoseIntake.fromMap(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to fetch today\'s doses: $e');
    }
  }

  /// Get doses for a date range
  Future<List<DoseIntake>> getDosesForDateRange(DateTime startDate, DateTime endDate) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final snapshot = await _firestore
          .collection('doseIntakes')
          .where('userId', isEqualTo: _userId!)
          .where('scheduledTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('scheduledTime', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('scheduledTime', descending: true)
          .get();

      return snapshot.docs.map((doc) => DoseIntake.fromMap(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to fetch doses for date range: $e');
    }
  }

  /// Stream of today's doses (real-time updates)
  Stream<List<DoseIntake>> getTodaysDosesStream() {
    if (_userId == null) {
      return Stream.error('User not authenticated');
    }

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _firestore
        .collection('doseIntakes')
        .where('userId', isEqualTo: _userId!)
        .where('scheduledTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('scheduledTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .orderBy('scheduledTime')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => DoseIntake.fromMap(doc.data())).toList());
  }

  /// Get dose history for a medication
  Future<List<DoseIntake>> getMedicationHistory(String medicationId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final snapshot = await _firestore
          .collection('doseIntakes')
          .where('userId', isEqualTo: _userId!)
          .where('medicationId', isEqualTo: medicationId)
          .orderBy('scheduledTime', descending: true)
          .get();

      return snapshot.docs.map((doc) => DoseIntake.fromMap(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to fetch medication history: $e');
    }
  }

  /// Get dose intake by ID
  Future<DoseIntake?> getDoseIntakeById(String doseIntakeId) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore.collection('doseIntakes').doc(doseIntakeId).get();

      if (!doc.exists) return null;

      final doseIntake = DoseIntake.fromMap(doc.data()!);

      if (doseIntake.userId != _userId!) throw Exception('Unauthorized access');

      return doseIntake;
    } catch (e) {
      throw Exception('Failed to fetch dose intake: $e');
    }
  }

  /// Get adherence statistics
  Future<Map<String, dynamic>> getAdherenceStats(DateTime startDate, DateTime endDate) async {
    if (_userId == null) throw Exception('User not authenticated');

    try {
      final doses = await getDosesForDateRange(startDate, endDate);

      final total = doses.length;
      final completed = doses.where((d) => d.status == 'completed').length;
      final skipped = doses.where((d) => d.status == 'skipped').length;
      final pending = doses.where((d) => d.status == 'pending').length;
      final missed = doses.where((d) => d.status == 'missed').length;

      final adherenceRate = total > 0 ? (completed / total * 100).toStringAsFixed(1) : '0';

      return {
        'total': total,
        'completed': completed,
        'skipped': skipped,
        'pending': pending,
        'missed': missed,
        'adherenceRate': '$adherenceRate%',
      };
    } catch (e) {
      throw Exception('Failed to calculate adherence stats: $e');
    }
  }
}
