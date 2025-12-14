import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;
  bool dailyReminder = true;
  String reminderTime = '08:00 AM';

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppBar(
            title: const Text('Settings'),
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Profile Section
                Container(
                  color: AppTheme.surfaceColor,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryColor,
                        ),
                        child: const Icon(Icons.person, color: Colors.white, size: 40),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        authProvider.currentUser?.displayName ?? 'User',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        authProvider.currentUser?.email ?? 'No email',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Notifications Section
                _buildSettingsSection(
                  title: 'Notifications',
                  children: [
                    _buildSettingTile(
                      icon: Icons.notifications,
                      title: 'Enable Notifications',
                      value: notificationsEnabled,
                      onChanged: (value) {
                        setState(() => notificationsEnabled = value);
                      },
                    ),
                    if (notificationsEnabled) ...[
                      const Divider(height: 0),
                      _buildSettingTile(
                        icon: Icons.alarm,
                        title: 'Daily Reminder',
                        value: dailyReminder,
                        onChanged: (value) {
                          setState(() => dailyReminder = value);
                        },
                      ),
                      if (dailyReminder) ...[
                        const Divider(height: 0),
                        Material(
                          color: Colors.transparent,
                          child: ListTile(
                            leading: const Icon(Icons.schedule,
                                color: AppTheme.primaryColor),
                            title: const Text('Reminder Time'),
                            trailing: Text(
                              reminderTime,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.primaryColor,
                                  ),
                            ),
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (time != null) {
                                setState(() {
                                  reminderTime = time.format(context);
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                // App Settings Section
                _buildSettingsSection(
                  title: 'App Settings',
                  children: [
                    _buildSettingLink(
                      icon: Icons.info,
                      title: 'About App',
                      onTap: () => _showAboutDialog(),
                    ),
                    const Divider(height: 0),
                    _buildSettingLink(
                      icon: Icons.privacy_tip,
                      title: 'Privacy Policy',
                      onTap: () {},
                    ),
                    const Divider(height: 0),
                    _buildSettingLink(
                      icon: Icons.description,
                      title: 'Terms & Conditions',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Account Section
                _buildSettingsSection(
                  title: 'Account',
                  children: [
                    _buildSettingLink(
                      icon: Icons.logout,
                      title: 'Logout',
                      color: AppTheme.dangerColor,
                      onTap: () => _showLogoutDialog(context, authProvider),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingsSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ),
        Container(
          color: AppTheme.surfaceColor,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppTheme.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingLink({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: color ?? AppTheme.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: color,
                      ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  size: 16, color: AppTheme.textTertiary),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Dose Up'),
        content: const Text(
          'Dose Up v1.0.0\n\nA smart medication tracking application to help you manage your medications efficiently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.signOut();
            },
            child: const Text('Logout', style: TextStyle(color: AppTheme.dangerColor)),
          ),
        ],
      ),
    );
  }
}
