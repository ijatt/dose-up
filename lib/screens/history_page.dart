import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final List<Map<String, dynamic>> history = [
    {
      'date': 'Today',
      'medications': [
        {'name': 'Aspirin', 'dosage': '500mg', 'time': '09:00 AM', 'status': 'Taken'},
        {'name': 'Vitamin D', 'dosage': '1000 IU', 'time': '02:00 PM', 'status': 'Taken'},
      ]
    },
    {
      'date': 'Yesterday',
      'medications': [
        {'name': 'Metformin', 'dosage': '850mg', 'time': '08:00 AM', 'status': 'Taken'},
        {'name': 'Lisinopril', 'dosage': '10mg', 'time': '06:00 PM', 'status': 'Missed'},
      ]
    },
    {
      'date': '2 days ago',
      'medications': [
        {'name': 'Aspirin', 'dosage': '500mg', 'time': '09:00 AM', 'status': 'Taken'},
        {'name': 'Vitamin D', 'dosage': '1000 IU', 'time': '02:00 PM', 'status': 'Taken'},
        {'name': 'Metformin', 'dosage': '850mg', 'time': '08:00 AM', 'status': 'Taken'},
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Medication History'),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final dayHistory = history[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dayHistory['date'] as String,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              ...((dayHistory['medications'] as List).map(
                (med) => _buildHistoryCard(med),
              )),
              if (index < history.length - 1) const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> medication) {
    final isTaken = medication['status'] == 'Taken';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTaken
              ? AppTheme.successColor.withOpacity(0.2)
              : AppTheme.dangerColor.withOpacity(0.2),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isTaken
                  ? AppTheme.successColor.withOpacity(0.1)
                  : AppTheme.dangerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isTaken ? Icons.check_circle : Icons.cancel,
              color: isTaken ? AppTheme.successColor : AppTheme.dangerColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medication['name'],
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      medication['dosage'],
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${medication['time']}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isTaken
                  ? AppTheme.successColor.withOpacity(0.1)
                  : AppTheme.dangerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              medication['status'],
              style: TextStyle(
                color: isTaken ? AppTheme.successColor : AppTheme.dangerColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
