import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:io' show Platform;

// نحتاج لاستيراد Platform

class AuthService {
  // تم تحديث الرابط ليدعم المحاكي كما ذكرنا سابقاً
  final String _baseUrl = Platform.isAndroid
      ? "http://10.0.2.2:8000/api/auth/register"
      : "http://localhost:8000/api/auth/register";

  final String _baseUrlforLogout = Platform.isAndroid
      ? "http://10.0.2.2:8000/api/auth/logout"
      : "http://localhost:8000/api/auth/logout";

  Future<Map<String, dynamic>> registerUser({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String password,
    // 🆕 إضافة حقل نوع المستخدم
    required String userType,
  }) async {
    final url = Uri.parse(_baseUrl);

    try {
      print("Registering user .... ");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'first_name': firstName,
          'last_name': lastName,
          'phone_number': phoneNumber,
          'password': password,
          'password_confirmation': password,
          'role': userType,
        }),
      );

      GetStorage storage = GetStorage();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = jsonDecode(response.body);
        final String? token = responseBody['token'];
        storage.write("auth_token", token);
        storage.write("user_name", firstName + lastName);
        storage.write("user_phone", phoneNumber);
        return {
          'success': true,
          'data': jsonDecode(response.body),
          'message': 'تم التسجيل بنجاح',
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'فشل التسجيل',
        };
      }
    } catch (e) {
      // ...
      return {'success': false, 'message': 'حدث خطأ في الاتصال: $e'};
    }
  }

  Future<Map<String, dynamic>> logout({required final String userToken}) async {
    final url = Uri.parse(_baseUrlforLogout);

    GetStorage storage = GetStorage();

    try {
      print("logout ...  ....    ..... ");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
      );

      // ... (بقية كود التعامل مع الاستجابة)
      if (response.statusCode == 200 || response.statusCode == 201) {
        // نجاح التسجيل

        storage.remove("user_name");
        storage.remove("user_phone");

        return {
          'success': true,
          'data': jsonDecode(response.body),
          'message': 'تم تسجيل الخروج',
        };
      } else {
        // ...
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'فشل تسجيل الخروج',
        };
      }
    } catch (e) {
      // ...
      return {'success': false, 'message': 'حدث خطأ في الاتصال: $e'};
    }
  }

  // مثال لـ Dart/Flutter
  static Future<bool> validateToken(String token) async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/user'),
      headers: {
        'Authorization': 'Bearer $token', // إرسال التوكن في رأس الطلب
      },
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      // إذا كانت 401 أو غير ذلك، فالتوكن غير صالح
      return false;
    }
  }
}
