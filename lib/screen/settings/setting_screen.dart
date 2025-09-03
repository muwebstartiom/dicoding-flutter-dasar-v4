import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:s2/provider/notif/notif_provider.dart';
import 'package:s2/provider/theme/theme_provider.dart';

class SettingsState extends ChangeNotifier {
  bool _processing = false;
  bool get processing => _processing;

  Future<void> toggleDailyReminder(BuildContext context, bool value) async {
    if (_processing) return;
    _processing = true;
    notifyListeners();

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
      _processing = false;
      notifyListeners();
    }
  }
}

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ChangeNotifierProvider(
      create: (_) => SettingsState(),
      child: Builder(
        builder: (context) {
          final state = context.watch<SettingsState>();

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
                        onChanged: state.processing
                            ? null
                            : (value) =>
                                  state.toggleDailyReminder(context, value),
                      );
                    },
                  ),
                ),
                if (state.processing)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
