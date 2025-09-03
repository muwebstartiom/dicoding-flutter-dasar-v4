import 'package:flutter/widgets.dart';
import '../../data/local/notification_service.dart';

class NotifProvider extends ChangeNotifier {
  final NotificationService notificationService;
  bool? _permission = false;

  NotifProvider(this.notificationService);

  bool? get permission => _permission;

  Future<bool?> requestPermissions() async {
    _permission = await notificationService.requestPermissions();
    notifyListeners();
    return _permission;
  }

  Future<void> scheduleDailyElevenAMNotification() async {
    await notificationService.cancelNotification();
    await notificationService.scheduleDailyElevenAMNotification();
  }

  Future<void> cancelNotification() async {
    await notificationService.cancelNotification();
  }
}
