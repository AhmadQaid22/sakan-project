import 'package:flutter/material.dart';
import 'package:sakan/providers/notifacationProvider.dart';

class Notifactiondemo extends StatefulWidget {
  const Notifactiondemo({super.key});

  @override
  State<Notifactiondemo> createState() => _NotifactiondemoState();
}

class _NotifactiondemoState extends State<Notifactiondemo> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                NotificationService().sendNotification(
                  title: "demo notification",
                  body: "jsdkskjdhkjsh",
                );
              },
              child: Text("notify"),
            ),
          ),
        ],
      ),
    );
  }
}
