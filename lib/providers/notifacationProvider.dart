import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_storage/get_storage.dart';

class NotificationService {
  // إنشاء نسخة مفردة (Singleton) للوصول للخدمة من أي مكان
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final _storage = GetStorage();
  final String _storageKey = 'notifications_history';

  // --- 1. دالة التهيئة (تُستدعى في الـ main) ---
  Future<void> initNotification() async {
    // إعدادات الأندرويد مع تحديد الأيقونة

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('ic_launcher');

    // إعدادات iOS
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        print("تم الضغط على الإشعار: ${details.payload}");
      },
    );
  }

  // --- 2. دالة إرسال الإشعار وتخزينه تلقائياً ---
  Future<void> sendNotification({
    required String title,
    required String body,
  }) async {
    // توليد ID تلقائي فريد (بناءً على الوقت الحالي)
    int autoId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'sakan_reminders_id', // الـ ID (للنظام فقط)
          'تذكيرات السكن', // الاسم (يظهر للمستخدم في الإعدادات)
          channelDescription:
              'هذه القناة مخصصة لإرسال تذكيرات دفع الإيجار', // وصف اختياري
          importance: Importance.max,
          priority: Priority.high,
          icon: 'ic_launcher',
        );
    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    // إظهار الإشعار
    await _notificationsPlugin.show(autoId, title, body, platformDetails);

    // تخزين الإشعار في Get Storage
    _saveToStorage(autoId, title, body);
  }

  // --- 3. دالة التخزين الداخلي ---
  void _saveToStorage(int id, String title, String body) {
    List<dynamic> history = _storage.read(_storageKey) ?? [];
    history.add({
      'id': id,
      'title': title,
      'body': body,
      'time': DateTime.now().toString(),
    });
    _storage.write(_storageKey, history);
  }

  // --- 4. دالة جلب السجل المخزن ---
  List<dynamic> getHistory() {
    return _storage.read(_storageKey) ?? [];
  }

  static void showNotification({required String title, required body}) {}
}
