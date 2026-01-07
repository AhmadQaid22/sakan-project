import 'package:flutter/foundation.dart';

class SearchFilterProvider with ChangeNotifier {
  double maxPrice = 5000.0;
  String city = 'Mazzie';

  void updateFilters({required double newMaxPrice, required String newCity , required String newDistrict}) {
    maxPrice = newMaxPrice;
    city = newCity;
    notifyListeners(); // لإعلام أي عنصر يستمع لهذا الكلاس بالتحديث
  }
}