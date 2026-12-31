import 'package:material_ui/material_ui.dart';

import '../services/event_store.dart';
import '../services/notification_service.dart';
import '../services/preferences_store.dart';
import '../theme/app_theme.dart';
import '../widgets/event_echo_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.prefs,
    required this.store,
  });

  final PreferencesStore prefs;
  final EventStore store;

  Future<void> _pickReminderDays(BuildContext context) async {
    final options = [1, 3, 7, 14];
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Default Reminder'),
        children: [
          for (final d in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(d),
              child: Text('$d ${d == 1 ? 'day' : 'days'} before'),
            ),
        ],
      ),
    );
    if (selected == null || !context.mounted) return;
    final ok = await prefs.setDefaultReminderDays(selected);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Default reminder set to $selected ${selected == 1 ? 'day' : 'days'} before.'
              : 'Could not save preference.',
        ),
        backgroundColor: ok ? AppTheme.primaryPurple : Colors.red.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([prefs, store]),
        builder: (context, _) {
          final uniquePeople = store.events.map((e) => e.name).toSet().length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Text(
                'Profile',
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const EventEchoLogo(size: 56),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prefs.displayName,
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$uniquePeople people • ${store.events.length} saved occasions',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined, color: AppTheme.primaryPurple),
                      title: const Text('Default Reminder'),
                      subtitle: Text(
                        '${prefs.defaultReminderDays} ${prefs.defaultReminderDays == 1 ? 'day' : 'days'} before each occasion',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickReminderDays(context),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.alarm_outlined, color: AppTheme.primaryPurple),
                      title: const Text('Enable Reminders'),
                      subtitle: Text(
                        NotificationService.instance.isPlatformSupported
                            ? 'Remind ${prefs.defaultReminderDays} days before & on the day'
                            : 'Device notifications unavailable on this platform',
                      ),
                      value: prefs.notificationsEnabled,
                      onChanged: (value) async {
                        await prefs.setNotificationsEnabled(value);
                        final msg = value
                            ? await NotificationService.instance.requestPermission()
                            : 'Reminders are turned off.';
                        if (value) {
                          await NotificationService.instance.syncBirthdayReminders(
                            events: store.events,
                            daysBefore: prefs.defaultReminderDays,
                            enabled: value,
                          );
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.storage_outlined, color: AppTheme.primaryPurple),
                      title: Text('Local Storage'),
                      subtitle: Text('People, events, and preferences persist on device'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
