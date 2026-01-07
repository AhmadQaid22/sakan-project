import 'dart:convert';
import 'dart:ffi';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Size;
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:provider/provider.dart';
import 'package:sakan/moduls/Apertment.dart';
import 'package:sakan/moduls/city.dart';
import 'package:sakan/moduls/feature.dart';
import 'package:sakan/providers/searchProvider.dart';
import 'package:sakan/providers/themeController.dart';
import 'package:sakan/screens/%D9%90ApartmentDetails.dart' hide MingCute;

class Searchpage extends StatefulWidget {
  const Searchpage({super.key});

  @override
  State<Searchpage> createState() => _SearchpageState();
}

class _SearchpageState extends State<Searchpage> {
  final List<String> properties = ["All", "Villa", "Apartment", "pendHouse"];
  String selectedProperty = "All";

  TextEditingController searchController = TextEditingController();

  // ملاحظات:
  // 1. يجب أن تكون هذه الكلاسات أو الدوال المساعدة متاحة (مثلاً، في ملفات منفصلة):
  //    - Apartment (موديل البيانات)
  //    - http (مكتبة طلبات HTTP)
  //    - jsonDecode (مكتبة dart:convert)
  //    - storage (مثلاً GetStorage أو SharedPreferences للوصول للتوكن)

  // افتراض تعريف المتغيرات الثابتة والمستخدمة
  final String bsaeUrl = '10.0.2.2:8000';
  final String apiUrl = '/api/apartment/search';
  // يفترض وجود هذا الكلاس للحالة
  // final storage = GetStorage();

  // ----------------------------------------------------
  // متغيرات الحالة في الكلاس (يفترض أنها داخل كلاس State)
  // ----------------------------------------------------
  double _maxPriceFilter = 500.0;
  String searchTitle = ""; // قد يُستخدم لفلتر البحث عن طريق العنوان
  String _selectedCity = '';
  String _selectedDistrict = '';
  // ----------------------------------------------------

  // ----------------------------------------------------
  // 1. دالة جلب الشقق (fetchApartments) - تم تعديلها لاستخدام المعلمات المُمررة فقط
  // ----------------------------------------------------
  Future<List<Apartment>> fetchApartments(
    double maxPrice,
    String title,
    String district, // يتم إهمالها حالياً ما لم يتم إضافتها لواجهة المستخدم
    String city,
    String userToken,
  ) async {
    print(
      "fetchApartments called with maxPrice: $maxPrice, title: $title, city: $city",
    );

    // ✨ استخدام المعلمات الممررة (maxPrice, title, city) لتكوين الـ URL
    Map<String, dynamic> params = {
      'max_price': maxPrice.toString(),
      'title': title,
      'city': city,
      'district': district, // تم تضمين فلتر المدينة في الـ API Call
    };

    Uri uri = Uri.http(bsaeUrl, apiUrl, params);

    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $userToken',
    };

    try {
      final response = await http.get(uri, headers: headers);

      switch (response.statusCode) {
        case 200:
          final Map<String, dynamic> data = jsonDecode(response.body);

          final List<dynamic> apartmentsJson =
              data['data'] as List<dynamic>? ?? [];

          return apartmentsJson
              .map(
                (jsonItem) =>
                    Apartment.fromJson(jsonItem as Map<String, dynamic>),
              )
              .toList();

        case 401:
          throw Exception('غير مصرح به: الرجاء تسجيل الدخول مرة أخرى.');
        case 404:
          throw Exception('نقطة النهاية غير موجودة.');
        case 500:
          throw Exception('خطأ داخلي في الخادم. حاول لاحقاً.');
        default:
          throw Exception(
            'فشل في جلب البيانات. حالة الكود: ${response.statusCode}',
          );
      }
    } on Exception catch (e) {
      print('حدث خطأ في الشبكة أو الاتصال: $e');
      throw Exception('فشل الاتصال بالخادم. تحقق من اتصالك بالإنترنت.');
    }
  }

  // ----------------------------------------------------
  // 2. دالة تطبيق فلاتر البحث - تم تبسيطها لإزالة التكرار
  // ----------------------------------------------------
  void _applyNewSearchFilter() {
    String userToken = storage.read('auth_token') ?? '';

    // يتم استدعاء fetchApartments باستخدام قيم الحالة المحدثة
    // (والتي تم تحديثها في دالة setState في نهاية _showCustomBottomSheet)
    setState(() {
      _apartmentsFuture = fetchApartments(
        _maxPriceFilter,
        searchTitle,
        _selectedDistrict, // يتم تمرير سلسلة فارغة للمقاطعة (District) حالياً
        _selectedCity,
        userToken,
      ); // استدعاء دالة جديدة لـ Future
    });

    // يفترض الوصول إلى التوكن من خلال "storage"

    // يتم استدعاء الدالة الرئيسية لجلب البيانات
    // fetchApartments(
    //   _maxPriceFilter,
    //   searchTitle,
    //   _selectedDistrict, // يتم تمرير سلسلة فارغة للمقاطعة (District) حالياً
    //   _selectedCity,
    //   userToken,
    // );
  }

  // ----------------------------------------------------
  // 3. دالة عرض النافذة المنبثقة (BottomSheet)
  // ----------------------------------------------------

  void _showCustomBottomSheet(BuildContext context) async {
    // القيم الأولية التي سيتم تعديلها داخل النافذة المنبثقة
    double tempMaxPrice = _maxPriceFilter;
    String tempCity = _selectedCity;
    String tempDistrict = _selectedDistrict;

    List<City> cityData = [
      City(name: "", cities: []),
      City(
        name: "Damascus",
        cities: [
          "",
          "Mazzie",
          "Damascus",
          "Al-Midan",
          "Kafar Souseh",
          "Baramkeh",
        ],
      ),
      City(
        name: "Homs",
        cities: [
          "",
          "Homs",
          "Al-Waer",
          "Al-Masharqa",
          "Al-Qusour",
          "Al Khalidia",
        ],
      ),
      City(
        name: "Hama",
        cities: ["", "Hama", "Al-Sultaniyah", "Al-Mahatta", "Al-Nuzha"],
      ),
      City(
        name: "Country of Damascus",
        cities: ["", "Douma", "Al-Tal", "Al-Qutayfah", "Al-Nabk"],
      ),
      City(
        name: "Latakia",
        cities: ["", "Latakia", "Al-Mina", "Al-Raml", "Al-Qastal"],
      ),
      City(
        name: "Tartouse",
        cities: ["", "Tartouse", "Baniyas", "Al-Shaykh Badr", "Safita"],
      ),
      City(name: "Daraa", cities: ["Daraa", "Al-Musayfirah", "Da'el", "Nawa"]),
      City(
        name: "AL Quneitra",
        cities: ["", "AL Quneitra", "Fiq", "Khirbet Ghazaleh", "El Bouathah"],
      ),
      City(
        name: "Dir Alzor",
        cities: ["", "Dir Alzor", "Al-Mayadin", "Al-Busayrah", "Al-Shuhayl"],
      ),
    ];

    List<String> governorateNamesList = cityData
        .map(
          (governorate) => governorate.name,
        ) // استخرج خاصية 'name' من كل كائن
        .toList();

    final newFilterValues = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateSheet) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: 500,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Text(
                        'تعديل فلاتر البحث',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),

                      // --- 1. فلتر السعر الأقصى (Slider) ---
                      Text(
                        'الحد الأقصى للسعر: ${tempMaxPrice.round()} \$',
                        style: const TextStyle(fontSize: 16),
                      ),
                      Slider(
                        value: tempMaxPrice,
                        min: 0,
                        max:500,
                        divisions: 60,
                        label: tempMaxPrice.round().toString(),
                        onChanged: (double newValue) {
                          setStateSheet(() {
                            tempMaxPrice = newValue;
                          });
                        },
                      ),

                      const SizedBox(height: 15),

                      // --- 2. فلتر اختيار المدينة (Dropdown) ---
                      // const Text('المدينة:', style: TextStyle(fontSize: 16)),
                      DropdownButtonFormField<String>(
                        hint: const Text('اختر المحافظة'),
                        decoration: InputDecoration(
                          helperText: "اختر المحافظة المراد البحث فيها",
                          filled: true,
                          label: const Text('المحافظة'),
                          hintText: "اختر المحافظة",
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 0,
                          ),
                        ),
                        value: tempDistrict,
                        isExpanded: true,
                        items: governorateNamesList
                            .map(
                              (e) => DropdownMenuItem<String>(
                                value: e,
                                child: Text(e),
                              ),
                            )
                            .toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setStateSheet(() {
                              tempDistrict = newValue;
                            });
                          }
                        },
                      ),
                      const Text('المدينة:', style: TextStyle(fontSize: 16)),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 0,
                          ),
                        ),
                        value: tempCity,
                        isExpanded: true,
                        items: cityData
                            .firstWhere((c) => c.name == tempDistrict)
                            .cities
                            .map(
                              (e) => DropdownMenuItem<String>(
                                value: e,
                                child: Text(e),
                              ),
                            )
                            .toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setStateSheet(() {
                              tempCity = newValue;
                            });
                          }
                        },
                      ),

                      const Spacer(),

                      // --- زر تطبيق الفلاتر وإرجاع القيم ---
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ButtonStyle(
                            shape: WidgetStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            padding: WidgetStateProperty.all(
                              const EdgeInsets.symmetric(vertical: 15),
                            ),
                            backgroundColor: WidgetStateProperty.all(
                              Colors.deepPurpleAccent,
                            ),
                          ),
                          onPressed: () {
                            print(
                              "Applying filters: maxPrice=$tempMaxPrice, city=$tempCity",
                            );
                            // إرجاع خريطة القيم المحدثة عند الضغط على الزر
                            Navigator.pop(context, {
                              'max_price': tempMaxPrice,
                              'city': tempCity,
                              'district': tempDistrict,
                            });
                          },
                          child: const Text(
                            'تطبيق الفلاتر',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    // --- معالجة القيم المرتجعة في الشاشة الرئيسية ---
    if (newFilterValues != null) {
      final double? newMaxPrice = newFilterValues['max_price'] as double?;
      final String? newCity = newFilterValues['city'] as String?;
      final String? newDistrict = newFilterValues['district'] as String?;

      if (newMaxPrice != null && newCity != null && newDistrict != null) {
        // 1. تحديث متغيرات حالة الشاشة الرئيسية
        setState(() {
          _maxPriceFilter = newMaxPrice;
          _selectedCity = newCity;
          _selectedDistrict = newDistrict;
        });
        _applyNewSearchFilter();
      }
    }
  }

  late Future<List<Apartment>> _apartmentsFuture;

  GetStorage storage = GetStorage();
  @override
  void initState() {
    _apartmentsFuture = fetchApartments(
      _maxPriceFilter,
      searchTitle,
      _selectedDistrict,
      _selectedCity,
      storage.read('auth_token') ?? '',
    );
    super.initState();
  }

  ThemeController themeController = ThemeController();

  @override
  Widget build(BuildContext context) {
    bool isDark = themeController.themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark ? Color(0xff121212) : Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? Color(0xff1e1e1e) : Colors.white,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "find Properties",
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 26,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 10),
                          SizedBox(
                            height: 50,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Container(
                                    margin: EdgeInsets.only(right: 10),
                                    height: 50,
                                    // height: 50,
                                    // width: 10,
                                    // color: const Color.fromARGB(255, 255, 142, 142),
                                    child: TextFormField(
                                      controller: searchController,
                                      onChanged: (value) {
                                        setState(() {
                                          searchTitle = value;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: isDark
                                            ? Color.fromARGB(255, 0, 0, 0)
                                            : const Color.fromARGB(
                                                255,
                                                236,
                                                236,
                                                236,
                                              ),
                                        border: OutlineInputBorder(
                                          borderSide: BorderSide.none,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          MingCute.search_3_line,
                                          color: const Color.fromARGB(
                                            255,
                                            165,
                                            165,
                                            165,
                                          ),
                                        ),
                                        hintText: "Search",
                                        hintStyle: TextStyle(
                                          color: isDark  ? Colors.white : Colors.black
                                        ),
                                      ),
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color.fromARGB(255, 219, 219, 219)
                                          : Colors.black87,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(10),
                                      ),
                                    ),
                                    height: 50,
                                    // width: 50,
                                    child: IconButton(
                                      onPressed: () {
                                        _showCustomBottomSheet(context);
                                      },
                                      icon: Icon(
                                        MingCute.settings_6_line,
                                        color: isDark
                                            ? Colors.black
                                            : const Color.fromARGB(
                                                255,
                                                230,
                                                230,
                                                230,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(5),
                              scrollDirection: Axis.horizontal,
                              itemCount: properties.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  // width: 100,
                                  decoration: const BoxDecoration(
                                    // color: Colors.white,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                  child: ElevatedButton(
                                    style: ButtonStyle(
                                      elevation: WidgetStateProperty.all(0),
                                      backgroundColor: WidgetStatePropertyAll(
                                        selectedProperty == properties[index]
                                            ? const Color.fromARGB(255, 87, 94, 5)
                                            : isDark
                                            ? Color(0xFF535353)
                                            : const Color.fromARGB(
                                                255,
                                                244,
                                                244,
                                                244,
                                              ),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        selectedProperty = properties[index];
                                        fetchApartments(
                                          _maxPriceFilter,
                                          selectedProperty,
                                          _selectedDistrict,
                                          _selectedCity,
                                          storage.read("auth_token"),
                                        );
                                      });
                                    },
                                    child: Text(
                                      properties[index],
                                      style: TextStyle(
                                        color:
                                            selectedProperty ==
                                                properties[index]
                                            ? Colors.white
                                            : isDark
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<List<Apartment>>(
                      future: _apartmentsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          // أثناء تحميل البيانات
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'خطأ في تحميل البيانات: ${snapshot.error}',
                            ),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          // في حالة عدم وجود بيانات
                          return const Center(
                            child: Text('لا توجد شقق لعرضها.'),
                          );
                        } else {
                          // عرض البيانات
                          final apartments = snapshot.data!;
                          bool isDark =
                              themeController.themeMode == ThemeMode.dark;

                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: apartments.length,
                            itemBuilder: (context, index) {
                              final apartment = apartments[index];
                              final List<Feature> features = apartment.features;
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ApartmentDetails(
                                        apartment: apartment,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(10),
                                  margin: const EdgeInsets.only(bottom: 15),
                                  // height: 360, // ارتفاع البطاقة، يمكنك ضبطه
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Color.fromARGB(255, 0, 0, 0)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.2),
                                        spreadRadius: 1,
                                        blurRadius: 5,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: 230,
                                        child: Stack(
                                          children: [
                                            Container(
                                              clipBehavior: Clip.antiAlias,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(10),
                                                ),
                                                // border: Border.all(),
                                              ),
                                              child: Container(
                                                width: double.infinity,
                                                height: 230,
                                                decoration: BoxDecoration(
                                                  // image: DecorationImage(
                                                  //   image: NetworkImage(
                                                  //     "http://10.0.2.2:8000/storage/${apartment.imageUrl}",
                                                  //   ),
                                                  //   fit: BoxFit.cover,
                                                  // ),
                                                ),
                                                child: CachedNetworkImage(
                                                          imageUrl:
                                                              "http://10.0.2.2:8000/storage/${apartment.imageUrl}",
                                                          fit: BoxFit.cover,
                                                          placeholder:
                                                              (context, url) =>
                                                                  CircularProgressIndicator(),
                                                          errorWidget:
                                                              (
                                                                context,
                                                                url,
                                                                error,
                                                              ) => Icon(
                                                                Icons.error,
                                                              ),
                                                        ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 5,
                                              left: 5,
                                              child: Container(
                                                alignment: Alignment.center,
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 0,
                                                  horizontal: 10,
                                                ),
                                                height: 25,
                                                decoration: BoxDecoration(
                                                  color:
                                                      Colors.deepPurpleAccent,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(20),
                                                      ),
                                                ),
                                                child: Text(
                                                  "FEATURED",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 5,
                                              bottom: 5,
                                              child: Container(
                                                alignment: Alignment.center,
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 0,
                                                  horizontal: 10,
                                                ),
                                                height: 25,
                                                decoration: BoxDecoration(
                                                  color: const Color.fromARGB(
                                                    123,
                                                    253,
                                                    253,
                                                    253,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(10),
                                                      ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      MingCute.star_fill,
                                                      color:
                                                          Colors.yellowAccent,
                                                      size: 15,
                                                    ),
                                                    SizedBox(width: 5),
                                                    Text(
                                                      apartment.averageRating
                                                          .toStringAsFixed(1),
                                                      style: TextStyle(
                                                        color: isDark
                                                            ? Colors.white
                                                            : Colors.white,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            apartment.title,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black,

                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Icon(
                                                MingCute.location_line,
                                                size: 12,
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black,
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                "${apartment.covariantArea}, ${apartment.city}",
                                                style: TextStyle(
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 20),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(
                                                    MingCute.bed_2_line,
                                                    size: 15,
                                                    color: isDark
                                                        ? Colors.white
                                                        : Colors.black,
                                                  ),
                                                  SizedBox(width: 5),
                                                  Text(
                                                    "${apartment.bedrooms}",
                                                    style: TextStyle(
                                                      color: isDark
                                                          ? Colors.white
                                                          : Colors.black,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Icon(
                                                    MingCute.bath_line,
                                                    size: 15,
                                                    color: isDark
                                                        ? Colors.white
                                                        : Colors.black,
                                                  ),
                                                  SizedBox(width: 5),
                                                  Text(
                                                    "${apartment.bathrooms}",
                                                    style: TextStyle(
                                                      color: isDark
                                                          ? Colors.white
                                                          : Colors.black,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.square_foot_outlined,
                                                    size: 15,
                                                    color: isDark
                                                        ? Colors.white
                                                        : Colors.black,
                                                  ),
                                                  SizedBox(width: 5),
                                                  Text(
                                                    "${apartment.sqft} sqrt",
                                                    style: TextStyle(
                                                      color: isDark
                                                          ? Colors.white
                                                          : Colors.black,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          Divider(
                                            color: const Color.fromARGB(
                                              255,
                                              208,
                                              208,
                                              208,
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text.rich(
                                                TextSpan(
                                                  text: "\$${apartment.price} ",
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w600,
                                                    color: isDark
                                                        ? Color(0xffBB86FC)
                                                        : Colors
                                                              .deepPurpleAccent,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text: "/mo",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.grey,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                height: 30,
                                                child: ElevatedButton(
                                                  style: ButtonStyle(
                                                    shape: const WidgetStatePropertyAll(
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                10,
                                                              ),
                                                            ),
                                                      ),
                                                    ),
                                                    elevation:
                                                        const WidgetStatePropertyAll(
                                                          0,
                                                        ),
                                                    backgroundColor:
                                                        WidgetStatePropertyAll(
                                                          isDark
                                                              ? Colors.white
                                                              : Color.fromARGB(
                                                                  255,
                                                                  0,
                                                                  0,
                                                                  0,
                                                                ),
                                                        ),
                                                  ),
                                                  onPressed: () {},
                                                  child: Text(
                                                    "Details",
                                                    style: TextStyle(
                                                      color: isDark
                                                          ? Colors.black
                                                          : Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
