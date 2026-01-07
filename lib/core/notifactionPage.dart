import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sakan/providers/notifacationProvider.dart'; // تأكد من اسم ملف الخدمة لديك

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _notificationService = NotificationService();
  final _storage = GetStorage();
  List _notificationsList = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications(); 
  }


  void _loadNotifications() {
    setState(() {
      _notificationsList = _storage.read('notifications_history') ?? [];
    });
  }

  // دالة لإرسال إشعار وتحديث القائمة في نفس الوقت
  Future<void> _sendAndRefresh() async {
    await _notificationService.sendNotification(
      title: "تنبيه جديد",
      body: "تمت إضافة عملية جديدة إلى السجل الخاص بك.",
    );
    _loadNotifications(); // تحديث الواجهة لرؤية الإشعار الجديد في القائمة
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("سجل الإشعارات"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              _storage.remove('notifications_history');
              _loadNotifications();
            },
          ),
        ],
      ),
      body: _notificationsList.isEmpty
          ? const Center(child: Text("لا توجد إشعارات حالياً"))
          : ListView.builder(
              itemCount: _notificationsList.length,
              reverse: false,
              itemBuilder: (context, index) {
                final item = _notificationsList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  elevation: 2, // إضافة ظل خفيف لتبدو أجمل
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE3F2FD),
                      child: Icon(
                        Icons.notifications_active,
                        color: Colors.blue,
                      ),
                    ),
                    title: Text(
                      item['title'] ?? "",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(item['body'] ?? ""),
                    trailing: Text(
                      item['time']?.toString().substring(11, 16) ?? "",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sendAndRefresh,
        label: const Text("إرسال إشعار"),
        icon: const Icon(Icons.add_alert),
      ),
    );
  }
}
