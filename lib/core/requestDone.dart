import 'package:flutter/material.dart';
import 'package:sakan/core/authCheckScreen.dart';
import 'package:shimmer/main.dart';

class Requestdone extends StatefulWidget {
  const Requestdone({super.key});

  @override
  State<Requestdone> createState() => _PageOneState();
}

class _PageOneState extends State<Requestdone> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Color(0xFFFFFFFF),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: SizedBox(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFFE2FBE8),
                    child: Icon(
                      Icons.task_alt,
                      color: Color(0xFF409948),
                      size: 45,
                    ),
                  ),
                  Padding(padding: EdgeInsetsGeometry.only(top: 12)),
                  Text(
                    "Request Sent!",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Padding(padding: EdgeInsetsGeometry.only(top: 12)),
                  Text(
                    "Your booking request has been sent the agent.They will contact you shortly to arrange a viewing.",
                    style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 30),

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF4E46DC),
                        minimumSize: Size(200, 50),
                      ),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MyApp(),
                          ),
                          ModalRoute.withName('/'),
                        );
                      },
                      child: Text(
                        "Back to Home",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}