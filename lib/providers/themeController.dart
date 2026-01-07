import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController with ChangeNotifier {
  // تعريف صندوق التخزين
  final _box = GetStorage();
  final _key = 'isDarkMode'; // المفتاح الذي سنخزن القيمة فيه

  // عند إنشاء الكلاس، نقوم بتحميل الثيم
  ThemeMode get themeMode {
    // قراءة القيمة المخزنة، إذا كانت null (أول مرة) نعتبرها false (فاتح)
    bool isDark = _box.read(_key) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // دالة التبديل والحفظ
  void toggleTheme() {
    // 1. معرفة الوضع الحالي
    bool isDark = _box.read(_key) ?? false;
    
    // 2. عكس القيمة وحفظها في التخزين
    _box.write(_key, !isDark);
    print("${isDark}           00000      0000000      00000 ");
    
    // 3. إعلام التطبيق بالتحديث
    notifyListeners(); 
  }
}