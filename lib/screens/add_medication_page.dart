import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/medication_provider.dart';

class AddMedicationPage extends StatefulWidget {
  const AddMedicationPage({super.key});

  @override
  State<AddMedicationPage> createState() => _AddMedicationPageState();
}

class _AddMedicationPageState extends State<AddMedicationPage> {
  final _formKey = GlobalKey<FormState>();
  String? _medicationName;
  String? _dosage;
  String? _type = 'tablet';
  String? _frequency = 'Once Daily';
  TimeOfDay _time = TimeOfDay.now();
  String? _purpose;
  String? _prescribedBy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Add Medication'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.medication,
                  color: AppTheme.primaryColor,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Medication Details',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Medication Name',
                  hintText: 'e.g., Aspirin',
                  prefixIcon: Icon(Icons.local_pharmacy),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter medication name';
                  }
                  return null;
                },
                onSaved: (value) => _medicationName = value,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Dosage',
                  hintText: 'e.g., 500mg',
                  prefixIcon: Icon(Icons.straighten),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter dosage';
                  }
                  return null;
                },
                onSaved: (value) => _dosage = value,
              ),
              const SizedBox(height: 16),
              Text(
                'Type',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.category),
                ),
                items: ['tablet', 'capsule', 'liquid', 'injection', 'cream', 'other']
                    .map((label) => DropdownMenuItem(
                          value: label,
                          child: Text(label),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => _type = value);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Frequency',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _frequency,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.repeat),
                ),
                items: ['Once Daily', 'Twice Daily', 'Three Times Daily', 'Four Times Daily', 'As Needed']
                    .map((label) => DropdownMenuItem(
                          value: label,
                          child: Text(label),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => _frequency = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Purpose (Optional)',
                  hintText: 'e.g., Pain relief',
                  prefixIcon: Icon(Icons.note),
                ),
                onSaved: (value) => _purpose = value,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Prescribed By (Optional)',
                  hintText: 'e.g., Dr. Smith',
                  prefixIcon: Icon(Icons.person),
                ),
                onSaved: (value) => _prescribedBy = value,
              ),
              const SizedBox(height: 16),
              Text(
                'Time of Day',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _time,
                      );
                      if (time != null) {
                        setState(() => _time = time);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _time.format(context),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const Icon(Icons.access_time, color: AppTheme.primaryColor),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      // Convert frequency to schedule times
                      List<String> scheduleTimes = [];
                      String timeStr = '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

                      if (_frequency == 'Once Daily') {
                        scheduleTimes = [timeStr];
                      } else if (_frequency == 'Twice Daily') {
                        int hour2 = (_time.hour + 12) % 24;
                        scheduleTimes = [timeStr, '${hour2.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}'];
                      } else if (_frequency == 'Three Times Daily') {
                        int hour2 = (_time.hour + 8) % 24;
                        int hour3 = (_time.hour + 16) % 24;
                        scheduleTimes = [
                          timeStr,
                          '${hour2.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                          '${hour3.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                        ];
                      } else if (_frequency == 'Four Times Daily') {
                        int hour2 = (_time.hour + 6) % 24;
                        int hour3 = (_time.hour + 12) % 24;
                        int hour4 = (_time.hour + 18) % 24;
                        scheduleTimes = [
                          timeStr,
                          '${hour2.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                          '${hour3.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                          '${hour4.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                        ];
                      } else {
                        scheduleTimes = [timeStr];
                      }

                      try {
                        await context.read<MedicationProvider>().addMedication(
                          name: _medicationName ?? '',
                          dosage: _dosage ?? '',
                          type: _type ?? 'tablet',
                          frequency: _frequency ?? 'Once Daily',
                          scheduleTimes: scheduleTimes,
                          purpose: _purpose ?? 'General health',
                          startDate: DateTime.now(),
                          sideEffects: [],
                          prescribedBy: _prescribedBy ?? 'Self',
                          refillsRemaining: 0,
                        );

                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${_medicationName} added successfully'),
                              backgroundColor: AppTheme.successColor,
                            ),
                          );
                        }
                      } catch (e) {
                        print('Error caught in UI: $e');
                        print('Error type: ${e.runtimeType}');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error adding medication: $e'),
                              backgroundColor: AppTheme.warningColor,
                              duration: const Duration(seconds: 5),
                            ),
                          );
                        }
                      }
                    }
                  },
                  child: const Text('Add Medication'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
