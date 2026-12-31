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

  void _showPermissionHelpDialog(BuildContext context, String reason) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enable Notifications'),
        content: Text(
          '$reason\n\nTo enable notifications on Android:\n'
          '1. Open Settings\n'
          '2. Go to Apps → EventEcho\n'
          '3. Tap Notifications\n'
          '4. Turn on "Allow notifications"',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Future<void> _editDisplayName(BuildContext context) async {
    final controller = TextEditingController(text: prefs.displayName);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Personal Details'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Your Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated == null || updated.isEmpty || !context.mounted) return;
    final ok = await prefs.setDisplayName(updated);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Profile name saved!' : 'Could not save name.'),
        backgroundColor: ok ? AppTheme.primaryPurple : Colors.red.shade700,
      ),
    );
  }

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

  Future<void> _pickGiftCategory(BuildContext context) async {
    const options = ['All', 'Cozy & Practical', 'Personalized Keepsakes', 'Experiences'];
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Preferred Gift Category'),
        children: [
          for (final c in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(c),
              child: Text(c),
            ),
        ],
      ),
    );
    if (selected == null || !context.mounted) return;
    final ok = await prefs.setPreferredGiftCategory(selected);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Preferred gift category: $selected' : 'Could not save preference.'),
        backgroundColor: ok ? AppTheme.primaryPurple : Colors.red.shade700,
      ),
    );
  }

  Future<void> _pickMessageStyle(BuildContext context) async {
    const options = ['Warm', 'Heartfelt', 'Short & Sweet'];
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Preferred Message Style'),
        children: [
          for (final s in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(s),
              child: Text(s),
            ),
        ],
      ),
    );
    if (selected == null || !context.mounted) return;
    final ok = await prefs.setPreferredMessageStyle(selected);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Preferred message style: $selected' : 'Could not save preference.'),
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
                child: InkWell(
                  onTap: () => _editDisplayName(context),
                  borderRadius: BorderRadius.circular(20),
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
                        const Icon(Icons.edit_outlined, color: AppTheme.primaryPurple),
                      ],
                    ),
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
                        if (value && !NotificationService.instance.permissionGranted) {
                          _showPermissionHelpDialog(context, msg);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.card_giftcard_outlined, color: AppTheme.primaryPurple),
                      title: const Text('Preferred Gift Category'),
                      subtitle: Text(prefs.preferredGiftCategory),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickGiftCategory(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.message_outlined, color: AppTheme.primaryPurple),
                      title: const Text('Preferred Message Style'),
                      subtitle: Text(prefs.preferredMessageStyle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickMessageStyle(context),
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
