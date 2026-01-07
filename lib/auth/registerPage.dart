import 'dart:ffi' hide Size;

import 'package:flutter/material.dart';
import 'package:sakan/images_picker.dart';
import 'package:sakan/services/auth/auth_service.dart';
import 'package:toastification/toastification.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen>
    with SingleTickerProviderStateMixin {
  // متغير للتحكم في حالة زر التبديل (Switch)
  bool _agreedToTerms = true;

  // ألوان مخصصة لتطابق التصميم
  final Color _primaryYellow = const Color(0xFFFDD85D);
  final Color _switchActiveColor = const Color(
    0xFFFF6B6B,
  ); // اللون الأحمر للتبديل
  final Color _borderColor = const Color(0xFFE0E0E0); // لون حدود الحقول
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  String userType = 'Renter';

  void changeUserTypeToRenter() {
    setState(() {
      userType = 'Renter';
      changeValueGradually(5);
    });
  }

  void changeUserTypeToOwner() {
    setState(() {
      userType = 'Owner';
      changeValueGradually(188);
    });
  }

  // 1. تعريف المتغيرات الأساسية
  int _currentValue = 5;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // 2. إعداد الـ AnimationController
    // duration: نصف ثانية (500 ميلي ثانية) كما طلبت
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  // 3. الدالة المطلوبة: تغيير القيمة العددية تدرجياً
  void changeValueGradually(int newValue) {
    // إنهاء أي تحريك سابق قبل البدء بالجديد
    if (_controller.isAnimating) {
      _controller.stop();
    }

    // إعداد الـ Tween (المحول) للتحريك من القيمة الحالية إلى القيمة الجديدة
    _animation = Tween<double>(
      begin: _currentValue.toDouble(), // ابدأ من القيمة الحالية
      end: newValue.toDouble(), // انتهِ عند القيمة الجديدة
    ).animate(_controller);

    // إضافة مستمع (Listener) لتحديث الواجهة في كل خطوة تحريك
    _animation.addListener(() {
      setState(() {
        // تحديث القيمة الحالية بجزء من قيمة الـ animation
        // نستخدم .round() أو .toInt() لأن قيمة الـ animation تكون double
        _currentValue = _animation.value.round();
      });
    });

    // إعادة ضبط الـ Controller وبدء التحريك
    _controller.reset();
    _controller.forward();
  }

  AuthService authService = AuthService();
  void register() async {
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();

    var response = await authService.registerUser(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phone,
      password: password,
      userType: userType,
    );

    if (response['success']) {
      // التسجيل ناجح
      print('Registration successful: ${response['data']}');
      toastification.show(
        alignment: Alignment.topCenter,

        type: ToastificationType.success,
        style: ToastificationStyle.flatColored,
        context: context, // optional if you use ToastificationWrapper
        title: Text('Sign in saccussfully'),
        description: Text("begin learning journey"),
        autoCloseDuration: const Duration(seconds: 5),
      );
      Navigator.of(context).pushAndRemoveUntil(
        // 1. الوجهة الجديدة (الصفحة التالية)
        MaterialPageRoute(builder: (context) => const ImageUploadScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      // فشل التسجيل
      toastification.show(
        alignment: Alignment.topCenter,

        type: ToastificationType.error,
        style: ToastificationStyle.flatColored,
        context: context, // optional if you use ToastificationWrapper
        title: Text('Sign in failed'),
        description: Text("Please try again"),
        autoCloseDuration: const Duration(seconds: 5),
      );
      print('Registration failed: ${response['message']}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.grey[200],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // العنوان الرئيسي
              const Text(
                'Create an Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              // const SizedBox(height: 8),
              // النص الفرعي
              Text(
                'Enter the fields below to get started',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),

              // حقول الإدخال
              SizedBox(
                height: 50,
                child: Stack(
                  children: [
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 255, 255, 255),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    Positioned(
                      top: 5,
                      left: _currentValue.toDouble(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 170,
                        height: 40,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(96, 0, 0, 0),
                              blurRadius: 7,
                              spreadRadius: 3,
                              offset: Offset(2, 4),
                            ),
                          ],
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.all(5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 170,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                shadowColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                                textStyle: WidgetStateProperty.all(
                                  const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: WidgetStateProperty.all(
                                  const Color.fromARGB(0, 255, 193, 7),
                                ),
                                shape:
                                    WidgetStateProperty.all<
                                      RoundedRectangleBorder
                                    >(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          12.0,
                                        ),
                                      ),
                                    ),
                              ),
                              onPressed: () {
                                changeUserTypeToRenter();
                              },
                              child: Text(
                                'Renter',
                                style: TextStyle(
                                  color: userType == "Renter"
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 170,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                shadowColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                                textStyle: WidgetStateProperty.all(
                                  const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: WidgetStateProperty.all(
                                  const Color.fromARGB(0, 255, 193, 7),
                                ),
                                shape:
                                    WidgetStateProperty.all<
                                      RoundedRectangleBorder
                                    >(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          12.0,
                                        ),
                                      ),
                                    ),
                              ),
                              onPressed: () {
                                changeUserTypeToOwner();
                              },
                              child: Text(
                                'Owner',
                                style: TextStyle(
                                  color: userType == "Owner"
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                      label: 'First Name',
                      controller: _firstNameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your first name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'last Name',
                      controller: _lastNameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your last name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    _buildTextField(
                      label: 'phone number',
                      controller: _phoneController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number';
                        } else if (value.length < 10) {
                          return 'phone number have to be at least 10 characters long';
                        } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                          return 'phone number must contain only digits';
                        } else if (value.length > 10) {
                          return 'phone number can\'t be more than 10 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Enter password',
                      isPassword: true,
                      controller: _passwordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        } else if (value.length < 6) {
                          return 'Password must be at least 6 characters long';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Confirm password',
                      isPassword: true,
                      controller: _confirmPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // زر الموافقة والشروط
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: _agreedToTerms,
                      activeColor: Colors.white,
                      activeTrackColor: _switchActiveColor,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey[300],
                      trackOutlineColor: WidgetStateProperty.all(
                        Colors.transparent,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _agreedToTerms = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: 'I agree to the ',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                        children: [
                          TextSpan(
                            text: 'Terms of service',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy policy.',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // زر التسجيل
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      register();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryYellow,
                    foregroundColor: Colors.black, // لون النص
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // دالة مساعدة لإنشاء حقول الإدخال بشكل متكرر وتصميم موحد
  Widget _buildTextField({
    required String? Function(String?) validator,
    required TextEditingController controller,
    required String label,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          controller: controller,
          obscureText: isPassword, // لإخفاء كلمة المرور
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: label,
            labelStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
            floatingLabelBehavior:
                FloatingLabelBehavior.auto, // يجعل العنوان يطفو للأعلى
            contentPadding: const EdgeInsets.symmetric(
              vertical: 18,
              horizontal: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _borderColor),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}
