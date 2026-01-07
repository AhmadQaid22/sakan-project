import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan/core/addApparment.dart';
import 'package:sakan/core/allBooking.dart';
import 'package:sakan/core/authCheckScreen.dart';
import 'package:sakan/core/balance.dart';
import 'package:sakan/moduls/user.dart';
import 'package:sakan/services/auth/auth_service.dart';
import 'package:toastification/toastification.dart';

class Profilepage extends StatefulWidget {
  const Profilepage({super.key});

  @override
  State<Profilepage> createState() => _ProfilepageState();
}

class _ProfilepageState extends State<Profilepage> {
  AuthService authService = AuthService();

  GetStorage storage = GetStorage();

  Future<Map<String, dynamic>?> fetchUserProfile() async {
    // 1. تعريف نقطة النهاية (API URL)
    // حسب الصورة: http://127.0.0.1:8000/api/users/profile
    const String apiUrl = 'http://10.0.2.2:8000/api/users/profile';

    // 2. تعريف رمز التصريح (Bearer Token)
    // يجب عليك استبدال هذه القيمة برمز التصريح الفعلي الذي تحصل عليه بعد تسجيل الدخول.
    String bearerToken = storage.read("auth_token") ?? '';

    // 3. تعريف رؤوس الطلب (Headers)
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // رأس التصريح المطلوب
      'Authorization': 'Bearer $bearerToken',
    };

    try {
      // إجراء طلب GET
      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      // التحقق من حالة الاستجابة
      if (response.statusCode == 200) {
        // 4. فك تشفير JSON وتحويله إلى خريطة (Map)
        // يتم افتراض أن الاستجابة تبدو كـ: {"user": {...}}
        final Map<String, dynamic> data = json.decode(response.body);

        print('تم جلب البيانات بنجاح:');
        print(data);

        return data; // يمكنك إرجاع الخريطة التي تحتوي على البيانات
      } else {
        // التعامل مع الأخطاء (مثل 401 Unauthorized أو 404 Not Found)
        print(
          'فشل في جلب بيانات المستخدم. حالة الاستجابة: ${response.statusCode}',
        );
        print('نص الاستجابة: ${response.body}');
        return null;
      }
    } catch (e) {
      // التعامل مع أخطاء الاتصال (مثل عدم وجود اتصال بالإنترنت أو خطأ في URI)
      print('حدث خطأ أثناء الاتصال بالخادم: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: fetchUserProfile(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // أثناء تحميل البيانات
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Text('خطأ في تحميل البيانات: ${snapshot.error}'),
          );
        } else if (!snapshot.hasData || snapshot.data!.toString().isEmpty) {
          // في حالة عدم وجود بيانات
          return const Center(child: Text('لا توجد شقق لعرضها.'));
        } else {
          final User user = User.fromJson(snapshot.data!['user']);
          return Scaffold(
            body: SafeArea(
              child: Container(
                color: Colors.grey[200],
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0XFFFFFFFF),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            spacing: 20,
                            children: [
                              Container(
                                height: 80,
                                width: 80,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      "http://10.0.2.2:8000/storage/${user.imageUrl}",
                                    ),
                                  ),
                                  color: Colors.grey,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                  border: Border.all(
                                    color: const Color.fromARGB(
                                      255,
                                      255,
                                      255,
                                      255,
                                    ),
                                    width: 2,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${user.firstName} ${user.lastName}",
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    user.role,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(user.balance),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.all(16),
                        children: [
                          Card(
                            elevation: 0,
                            color: Colors.white,
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MyOrder(userId: user.id,),
                                  ),
                                );
                              },
                              leading: const Icon(
                                MingCute.shopping_bag_2_line,
                                color: Color(0xFF4E45DC),
                                size: 25,
                              ),
                              title: const Text(
                                'My Orders',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: const Text('2 active orders'),
                              trailing: const Icon(MingCute.right_line),
                            ),
                          ),
                          SizedBox(height: 10),
                          Card(
                            elevation: 0,
                            color: Colors.white,
                            child: ListTile(
                              onTap: () {
                                if (user.role == "owner") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AddPropertyPage(userId: user.id),
                                    ),
                                  );
                                } else {
                                  toastification.show(
                                    alignment: Alignment.topCenter,

                                    type: ToastificationType.warning,
                                    style: ToastificationStyle.flatColored,
                                    context:
                                        context, // optional if you use ToastificationWrapper
                                    title: Text('warning'),
                                    description: Text("you have to be owner to add propereties!"),
                                    autoCloseDuration: const Duration(
                                      seconds: 5,
                                    ),
                                  );
                                }
                              },
                              leading: const Icon(
                                MingCute.location_2_line,
                                color: Color(0xFF4E45DC),
                                size: 30,
                              ),
                              title: const Text(
                                'My Propereties',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: const Text('3 addresses'),
                              trailing: const Icon(MingCute.right_line),
                            ),
                          ),
                          SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Balance(),
                                  ),
                                );
                              },
                              leading: const Icon(
                                MingCute.card_pay_line,
                                color: Color(0xFF4E45DC),
                                size: 30,
                              ),
                              title: const Text(
                                'Payment Methods',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: const Text('Visa ending in 4242'),
                              trailing: const Icon(MingCute.right_line),
                            ),
                          ),
                          SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: const Icon(
                                MingCute.settings_3_line,
                                color: Color(0xFF4E45DC),
                                size: 30,
                              ),
                              title: const Text(
                                'Settings',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: const Text('Notifications, Password'),
                              trailing: const Icon(MingCute.right_line),
                            ),
                          ),
                          SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: const Icon(
                                MingCute.look_right_line,
                                color: Colors.red,
                                size: 30,
                              ),
                              title: const Text(
                                'Log Out',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              trailing: const Icon(MingCute.right_line),
                              onTap: () {
                                authService
                                    .logout(
                                      userToken: storage.read("auth_token"),
                                    )
                                    .whenComplete(() {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AuthCheckerScreen(),
                                        ),
                                        ModalRoute.withName('/'),
                                      );
                                    });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      },
    );
  }
}
