import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sakan/auth/registerPage.dart';
import 'dart:convert';
import 'package:sakan/view/sakanHomePage.dart';

// شاشة تسجيل الدخول
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // مفاتيح للتحكم في حقول النص
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // حالة لعرض مؤشر التحميل أثناء الاتصال بالـ API
  bool _isLoading = false;
  // حالة لإظهار/إخفاء كلمة المرور
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    // التخلص من المتحكمات عند إغلاق الشاشة
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // الدالة الخاصة بالتعامل مع API تسجيل الدخول
  Future<void> _handleLogin() async {
    // تحقق بسيط من أن الحقول ليست فارغة
    if (_phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      // يمكنك عرض رسالة خطأ هنا
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إدخال البريد الإلكتروني وكلمة المرور'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true; // بدء التحميل
    });

    GetStorage storage = GetStorage();

    try {
      // استبدل هذا بعنوان الـ API الفعلي الخاص بك
      const String apiUrl = 'http://10.0.2.2:8000/api/auth/login';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': _phoneController.text,
          'password': _passwordController.text,
        }),
      );

      // التحقق من حالة الاستجابة
      if (response.statusCode == 200) {
        // تسجيل الدخول ناجح
        final responseBody = jsonDecode(response.body);

        final String? token = responseBody['token']; 
      
      if (token != null) {
        // 2. تخزين الرمز المُمَيَّز بأمان
        await storage.write('auth_token', token);
        
        // رسالة نجاح وتوجيه المستخدم
        print(token);
        print("${responseBody['user']['id']}    iiiiii i iii i ii i ");
        // Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => HomeScreen()));
      } else {
        // رسالة خطأ إذا لم يتم إرجاع التوكن
      }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('تم تسجيل الدخول بنجاح!')));
        // التوجيه إلى الشاشة الرئيسية
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => NavigationScreen()));
      } else {
        // فشل في تسجيل الدخول (مثلاً، خطأ في البيانات)
        final error =
            jsonDecode(response.body)['message'] ?? 'فشل تسجيل الدخول';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    } catch (e) {
      // التعامل مع أخطاء الشبكة
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في الاتصال بالشبكة: $e')));
    } finally {
      setState(() {
        _isLoading = false; // إنهاء التحميل
      });
    }
  }
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // تلوين الخلفية باللون الأخضر الفاتح كما في الصورة
    return Container(
      color: const Color(0xFFF1F7EE),
      child: Scaffold(
        backgroundColor: Colors.transparent, // لجعل خلفية Scaffold شفافة
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // أيقونة الرجوع (السهم)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () {}, // إجراء الرجوع
                  ),
                ),

                const SizedBox(height: 20),

                // أيقونة المنزل والنبتة
                Center(
                  child: Container(
                    // padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // color: const Color(0xFFE8F1E4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image(image: AssetImage("assets/logo.png" ), width: 100, height: 100) // افتراض أيقونة نبتة
                  ),
                ),

                const SizedBox(height: 30),

                // نص الترحيب
                const Text(
                  'Welcome back, log in\nand start exploring',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 40),

                // حقل البريد الإلكتروني
               Form(
                key: _formKey,
                child: Column(
                children: [
                   TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      else if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value)) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),

                const SizedBox(height: 20),

                // حقل كلمة المرور
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    else if (value.length < 6) {
                      return 'Password must be at least 6 characters long';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
                ],
               )),

                const SizedBox(height: 10),

                // نص "نسيت كلمة المرور؟"
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Forgot your password?',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // زر تسجيل الدخول (Login Button)
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading && !_formKey.currentState!.validate()
                        ? null
                        : _handleLogin, // تعطيل الزر أثناء التحميل
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFCC33), // اللون الأصفر
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.0),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black, // النص باللون الأسود
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 30),

                const SizedBox(height: 30),

                // نص "Don't have an account? Sign Up"
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?"),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder:(context) =>CreateAccountScreen()  ));
                      },
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
