import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  int selectedDay = 0;

  final Map<int, List<Map<String, dynamic>>> schedule = {
    0: [
      {'name': 'Aspirin', 'dosage': '500mg', 'time': '09:00 AM', 'taken': true},
      {'name': 'Vitamin D', 'dosage': '1000 IU', 'time': '02:00 PM', 'taken': false},
    ],
    1: [
      {'name': 'Metformin', 'dosage': '850mg', 'time': '08:00 AM', 'taken': true},
      {'name': 'Lisinopril', 'dosage': '10mg', 'time': '06:00 PM', 'taken': false},
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Schedule'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Day Selector
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: days.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedDay = index),
                    child: Container(
                      width: 70,
                      decoration: BoxDecoration(
                        color: selectedDay == index
                            ? AppTheme.primaryColor
                            : AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedDay == index
                              ? AppTheme.primaryColor
                              : AppTheme.borderColor,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            days[index],
                            style: TextStyle(
                              color: selectedDay == index
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${18 + index}',
                            style: TextStyle(
                              color: selectedDay == index
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Tab Bar
          Material(
            color: AppTheme.surfaceColor,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.primaryColor,
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
              ],
            ),
          ),
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildScheduleList(schedule[selectedDay] ?? []),
                _buildScheduleList(schedule[selectedDay]?.where((m) => !m['taken']).toList() ?? []),
                _buildScheduleList(schedule[selectedDay]?.where((m) => m['taken']).toList() ?? []),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleList(List<Map<String, dynamic>> medications) {
    if (medications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today,
              size: 48,
              color: AppTheme.borderColor,
            ),
            const SizedBox(height: 12),
            Text(
              'No medications scheduled',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: medications.length,
      itemBuilder: (context, index) {
        final med = medications[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: med['taken']
                    ? AppTheme.successColor.withOpacity(0.1)
                    : AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                med['taken'] ? Icons.check_circle : Icons.schedule,
                color:
                    med['taken'] ? AppTheme.successColor : AppTheme.primaryColor,
              ),
            ),
            title: Text(med['name']),
            subtitle: Text('${med['dosage']} • ${med['time']}'),
            trailing: Icon(
              med['taken'] ? Icons.check_circle : Icons.radio_button_unchecked,
              color: med['taken'] ? AppTheme.successColor : AppTheme.textTertiary,
            ),
            onTap: () {},
          ),
        );
      },
    );
  }
}
