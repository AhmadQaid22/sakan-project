import 'package:flutter/material.dart';

class WelcomeBackPage extends StatefulWidget {
  const WelcomeBackPage({super.key});
  @override
  State<WelcomeBackPage> createState() => WelcomeBackPageState();
}
class WelcomeBackPageState extends State<WelcomeBackPage> {
  // المتغير الذي يتحكم في إخفاء النص. القيمة الافتراضية هي الإخفاء (true).
  bool _isObscure = true;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Card(
        elevation: 8,
        child: TextFormField(
          // 1. تفعيل إخفاء النص بناءً على الحالة
          obscureText: _isObscure,         
          decoration: InputDecoration(
            label: const Text("Password", style: TextStyle(fontSize: 14)),
            border: const OutlineInputBorder(),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(
                color: Color(0xFF4E45DC),
                width: 2,
              ),
            ),
            fillColor: Colors.white,
            filled: true,
            // 2. إضافة أيقونة العين (Suffix Icon)
            suffixIcon: IconButton(
              icon: Icon(
                // اختيار الأيقونة بناءً على حالة الإخفاء/الإظهار
                _isObscure ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey,
              ),
              // عند الضغط، قم بتبديل حالة الإخفاء
              onPressed: () {
                setState(() {
                  _isObscure = !_isObscure;
                });
              },
            ),
          ),
        ),
      ),
    );
  }
}
// -------------------------------------------------------------
// الأداة الرئيسية (تم تعديلها لاستخدام PasswordInputField)
// -------------------------------------------------------------
class WelcomeBack extends StatelessWidget {
  const WelcomeBack({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 2,
        // back button
        leading: IconButton(onPressed:(){
          Navigator.pop(context);
        }, icon: const Icon(Icons.arrow_back_ios,color:Colors.black,)),
        ),    
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //Padding غير صالحة
              const SizedBox(height: 20),
              Center(
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.deepPurple,
                  child: const CircleAvatar(
                    radius: 59,
                    backgroundImage: AssetImage('lib/images/1764699172900.jpg'),
                  ),
                ),
              ),
              const Text(
                "Welcome back.",
                style: TextStyle(
                  fontSize: 32,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Log in and start exploring!",
                style: TextStyle(
                  fontSize: 25,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  elevation: 8,
                  child: TextFormField(
                    decoration: const InputDecoration(label: Text(
                        "Email Address",
                        style: TextStyle(fontSize: 14),
                      ),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Color(0xFF4E45DC),
                          width: 2,
                        ),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ),
              ),
              const WelcomeBackPage(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Forget your Password?..",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 40,
              ),
            ElevatedButton(
                  style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF4E45DC),
                  minimumSize: Size(300, 50),
                  foregroundColor: Colors.white,),
                  onPressed:(){} , child:Text("Log in",style: TextStyle(fontSize: 18))),
               SizedBox(
                  height: 20,
              ),
           ElevatedButton(
                    style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4E45DC),
                     minimumSize: Size(300, 50),
                    foregroundColor: Colors.white,),
                    onPressed:(){} , child:Text("Create account",style: TextStyle(fontSize: 18),)),
            ],
          ),
        ),
      ),
    );
  }
}