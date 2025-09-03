import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:s2/provider/notif/notif_provider.dart';
import 'package:s2/provider/theme/theme_provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _processing = false;

  Future<void> _toggleDailyReminder(BuildContext context, bool value) async {
    if (_processing) return;
    setState(() => _processing = true);

    final theme = context.read<ThemeProvider>();
    final notif = context.read<NotifProvider>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      if (value) {
        final granted = await notif.requestPermissions();
        if (granted == true) {
          await notif.scheduleDailyElevenAMNotification();
          await theme.saveReminderSetting(true);
          messenger.showSnackBar(
            const SnackBar(content: Text('Daily reminder ON (11:00 AM)')),
          );
        } else {
          messenger.showSnackBar(
            const SnackBar(content: Text('Permission denied')),
          );
        }
      } else {
        await notif.cancelNotification();
        await theme.saveReminderSetting(false);
        messenger.showSnackBar(
          const SnackBar(content: Text('Daily reminder OFF')),
        );
      }
    } finally {
      setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(color: cs.onPrimary)),
        leading: BackButton(color: cs.onPrimary),
        backgroundColor: cs.primary,
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Daily Notification'),
            subtitle: const Text('Get reminder to eat lunch at 11 AM'),
            trailing: Consumer<ThemeProvider>(
              builder: (context, provider, _) {
                return Switch.adaptive(
                  value: provider.isReminderEnabled,
                  onChanged: _processing
                      ? null
                      : (value) => _toggleDailyReminder(context, value),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
