import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dose_up/models/medication.dart';
import 'package:dose_up/models/dose_intake.dart';
import 'package:dose_up/services/medication_service.dart';

class MedicationProvider extends ChangeNotifier {
  final MedicationService _medicationService = MedicationService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // State variables
  List<Medication> _medications = [];
  List<DoseIntake> _todaysDoses = [];
  Map<String, dynamic> _adherenceStats = {};
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Medication> get medications => _medications;
  List<DoseIntake> get todaysDoses => _todaysDoses;
  Map<String, dynamic> get adherenceStats => _adherenceStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Medication> get activeMedications => _medications.where((m) => m.isActive).toList();

  // Get today's dose summary
  int get totalDosesToday => _todaysDoses.length;
  int get completedDosesToday => _todaysDoses.where((d) => d.status == 'completed').length;
  int get pendingDosesToday => _todaysDoses.where((d) => d.status == 'pending').length;

  double get todayAdherenceRate {
    if (totalDosesToday == 0) return 0;
    return (completedDosesToday / totalDosesToday) * 100;
  }

  MedicationProvider() {
    // Listen to auth state changes to refetch medications when user logs in/out
    _auth.authStateChanges().listen((user) {
      print('Auth state changed - user: ${user?.uid}');
      if (user != null) {
        // User logged in - fetch their medications
        initialize();
      } else {
        // User logged out - clear medications
        _clearMedications();
      }
    });
  }

  void _clearMedications() {
    print('Clearing medications due to logout');
    _medications = [];
    _todaysDoses = [];
    notifyListeners();
  }

  // Initialize provider
  Future<void> initialize() async {
    await fetchMedications();
    await fetchTodaysDoses();
  }

  // ==================== MEDICATION OPERATIONS ====================

  /// Add new medication
  Future<void> addMedication({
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
    _setLoading(true);
    _errorMessage = null;

    try {
      final medication = await _medicationService.addMedication(
        name: name,
        dosage: dosage,
        type: type,
        frequency: frequency,
        scheduleTimes: scheduleTimes,
        purpose: purpose,
        startDate: startDate,
        endDate: endDate,
        sideEffects: sideEffects,
        prescribedBy: prescribedBy,
        notes: notes,
        refillsRemaining: refillsRemaining,
      );

      _medications.add(medication);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Fetch all medications
  Future<void> fetchMedications() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _medications = await _medicationService.getMedications();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Update medication
  Future<void> updateMedication({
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
    _setLoading(true);
    _errorMessage = null;

    try {
      final updatedMedication = await _medicationService.updateMedication(
        medicationId: medicationId,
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
      );

      final index = _medications.indexWhere((m) => m.id == medicationId);
      if (index != -1) {
        _medications[index] = updatedMedication;
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Delete medication
  Future<void> deleteMedication(String medicationId) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _medicationService.deleteMedication(medicationId);
      _medications.removeWhere((m) => m.id == medicationId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Deactivate medication
  Future<void> deactivateMedication(String medicationId) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _medicationService.deactivateMedication(medicationId);
      final index = _medications.indexWhere((m) => m.id == medicationId);
      if (index != -1) {
        _medications[index] = _medications[index].copyWith(isActive: false);
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Refill medication
  Future<void> refillMedication(String medicationId, int quantity) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _medicationService.refillMedication(medicationId, quantity);
      await fetchMedications();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // ==================== DOSE INTAKE OPERATIONS ====================

  /// Fetch today's doses
  Future<void> fetchTodaysDoses() async {
    _errorMessage = null;

    try {
      _todaysDoses = await _medicationService.getTodaysDoses();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Mark dose as taken
  Future<void> markDoseAsTaken(String doseIntakeId) async {
    _errorMessage = null;

    try {
      await _medicationService.markDoseAsTaken(doseIntakeId);
      
      final index = _todaysDoses.indexWhere((d) => d.id == doseIntakeId);
      if (index != -1) {
        _todaysDoses[index] = _todaysDoses[index].copyWith(
          isTaken: true,
          status: 'completed',
          takenTime: DateTime.now(),
        );
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Mark dose as skipped
  Future<void> markDoseAsSkipped(String doseIntakeId, {String? reason}) async {
    _errorMessage = null;

    try {
      await _medicationService.markDoseAsSkipped(doseIntakeId, reason: reason);
      
      final index = _todaysDoses.indexWhere((d) => d.id == doseIntakeId);
      if (index != -1) {
        _todaysDoses[index] = _todaysDoses[index].copyWith(
          isTaken: false,
          status: 'skipped',
          notes: reason,
        );
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetch medication history
  Future<List<DoseIntake>> fetchMedicationHistory(String medicationId) async {
    _errorMessage = null;

    try {
      return await _medicationService.getMedicationHistory(medicationId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Fetch adherence statistics
  Future<void> fetchAdherenceStats(DateTime startDate, DateTime endDate) async {
    _errorMessage = null;

    try {
      _adherenceStats = await _medicationService.getAdherenceStats(startDate, endDate);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Get medication by ID
  Medication? getMedicationById(String medicationId) {
    try {
      return _medications.firstWhere((m) => m.id == medicationId);
    } catch (e) {
      return null;
    }
  }

  /// Get upcoming doses (next 24 hours)
  List<DoseIntake> getUpcomingDoses() {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    return _todaysDoses
        .where((d) => d.scheduledTime.isAfter(now) && d.scheduledTime.isBefore(tomorrow))
        .toList();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Private helper
  void _setLoading(bool loading) {
    _isLoading = loading;
  }
}
