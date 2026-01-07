import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sakan/services/auth/auth_service.dart';
import 'package:sakan/view/sakanHomePage.dart';
import 'package:sakan/view/wl.dart';

class AuthCheckerScreen extends StatefulWidget {
  @override
  _AuthCheckerScreenState createState() => _AuthCheckerScreenState();
}

class _AuthCheckerScreenState extends State<AuthCheckerScreen> {

  GetStorage storage = GetStorage();

 
  void  _checkAuthStatus() async {
    final String? token = await storage.read('auth_token'); 

    if (token == null) {

        Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(context) => OnboardingScreen(), ));
    } else {

      bool isValid = await AuthService.validateToken(token);

      if (isValid) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(context) => NavigationScreen(), ));
      } else {
        // 4. التوكن منتهي الصلاحية: اذهب إلى شاشة تسجيل الدخول
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(context) => OnboardingScreen(), ));
      }
    }
  }

   @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }


  @override
  Widget build(BuildContext context) {
    // عرض شاشة تحميل بسيطة أثناء التحقق
    return Scaffold(
      body: Container(
        color: Color(0xff2D4F2B),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/logo.png", width: 100, height: 100),
              SizedBox(height: 20,),
              CircularProgressIndicator(color: Colors.white,)
            ],
          ),
        ),
      )
    );
  }
}