import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan/providers/notifacationProvider.dart';
import 'package:sakan/screens/bookingsPage.dart';
import 'package:sakan/screens/homePageScreen.dart';
import 'package:sakan/screens/profilePage.dart';
import 'package:sakan/screens/searchPage.dart';

class item {
  String title;
  IconData selectedIcon;
  IconData unSelectedIcon;

  item({
    required this.selectedIcon,
    required this.title,
    required this.unSelectedIcon,
  });
}

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationScreen> {
  int currentPageIndex = 0;

  List<item> items = [
    item(
      selectedIcon: MingCute.home_1_line,
      title: "home",
      unSelectedIcon: MingCute.home_1_fill,
    ),
    item(
      selectedIcon: MingCute.home_1_line,
      title: "search",
      unSelectedIcon: MingCute.home_1_fill,
    ),

    item(
      selectedIcon: MingCute.home_1_line,
      title: "bokking",
      unSelectedIcon: MingCute.home_1_fill,
    ),

    item(
      selectedIcon: MingCute.home_1_line,
      title: "profile",
      unSelectedIcon: MingCute.home_1_fill,
    ),
  ];

  // في ملف home_screen.dart (StatefulWidget)

  @override
  void initState() {
    super.initState();
    // استدعاء دالة الفحص الدوري بمجرد تشغيل الصفحة
    startBookingCheckTimer();
  }

  GetStorage storage = GetStorage();

  void startBookingCheckTimer() {
    // فحص كل 15 ثانية مثلاً
    Timer.periodic(Duration(seconds: 5), (timer) async {
      // 1. استدعاء الـ API من Laravel
      String userToken = await storage.read("auth_token");

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
      };

      var response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/bookings/check-update'),
        headers: headers,
      );
      var data = json.decode(response.body);

      if (response.statusCode == 200) {
        if (data['should_notify'] == 1) {
          _sendAndRefresh(data['status']);
        } else {
          print("-=====-=-=-=---=-");
          print("no notificarions for now");
          print("-=====-=-=-=---=-");
        }
      } else {
        print("falied to check  ====== = = == = = ");
      }
    });
  }

  Future<void> _sendAndRefresh(String status) async {
    await _notificationService.sendNotification(
      title: "تنبيه جديد",
      body: status == "accepted" ? "Your booking has acceptted! " : "Your booking has rejected!",
    );
  }

  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.grey[50],
          onDestinationSelected: (int index) {
            setState(() {
              currentPageIndex = index;
            });
          },
          indicatorColor: Colors.amber,
          selectedIndex: currentPageIndex,
          destinations: const <Widget>[
            NavigationDestination(
              selectedIcon: Icon(MingCute.home_3_fill),
              icon: Icon(MingCute.home_3_line),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Badge(child: Icon(MingCute.search_3_line)),
              selectedIcon: Badge(child: Icon(MingCute.search_3_fill)),
              label: 'search',
            ),
            NavigationDestination(
              icon: Badge(
                label: Text('2'),
                child: Icon(MingCute.calendar_2_line),
              ),
              selectedIcon: Badge(
                label: Text('2'),
                child: Icon(MingCute.calendar_2_fill),
              ),
              label: 'bookings',
            ),
            NavigationDestination(
              icon: Badge(label: Text('2'), child: Icon(MingCute.user_2_line)),
              selectedIcon: Badge(
                label: Text('2'),
                child: Icon(MingCute.user_2_fill),
              ),
              label: 'profile',
            ),
          ],
        ),
        body: <Widget>[
          Homepagescreen(),
          Searchpage(),
          Bookingspage(),
          Profilepage(),
        ][currentPageIndex],

        // Stack(
        //   children: [
        //     Container(
        //       child: <Widget>[
        //         Homepagescreen(),
        //         Homrtest(),
        //         Bookingspage(),
        //         Profilepage(),
        //       ][currentPageIndex],
        //     ),
        //     Align(
        //       alignment: Alignment.bottomCenter,
        //       child: Container(
        //         height: 70,
        //         margin: EdgeInsets.all(15),
        //         padding: EdgeInsets.all(10),
        //         decoration: BoxDecoration(
        //           color: Colors.black,
        //           borderRadius: BorderRadius.all(Radius.circular(15)),
        //         ),
        //         child: Row(children: [

        //           ],
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
      ),
    );
  }
}
