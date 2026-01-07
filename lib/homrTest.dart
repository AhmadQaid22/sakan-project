import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:sakan/moduls/Apertment.dart';
import 'package:sakan/moduls/feature.dart';
import 'package:sakan/providers/themeController.dart';

class Homrtest extends StatefulWidget {
  const Homrtest({super.key});

  @override
  State<Homrtest> createState() => _HomrtestState();
}

class _HomrtestState extends State<Homrtest> {
  GetStorage storage = GetStorage();

  String searchTitle = "";
  List<Apartment> apartments = [];
  TextEditingController searchController = TextEditingController();

  String apiUrl = 'http://10.0.2.2:8000/api/apartments';

  Future<List<Apartment>> fetchApartments(String userToken) async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $userToken',
    };

    try {
      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      switch (response.statusCode) {
        case 200:
          final Map<String, dynamic> data = jsonDecode(response.body);

          // ✨ الوصول إلى مصفوفة الشقق
          final List<dynamic> apartmentsJson =
              data['apartments'] as List<dynamic>? ?? [];

          print(apartments.toString());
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

  List<Color> apColors = [];

  // void getColor (){
  //   for(int i =0; i<apa)
  // }

  Future<Color> getDominantColor(String imagePath) async {
    // لاستخدام Image.asset، يجب توفير AssetImage
    final ImageProvider imageProvider = AssetImage(imagePath);

    try {
      final PaletteGenerator paletteGenerator =
          await PaletteGenerator.fromImageProvider(
            imageProvider,
            maximumColorCount: 16, // عدد البكسلات التي سيتم تحليلها
          );

      // محاولة الحصول على لون معتم وغير مشبع (Dark Muted Color)
      // إذا لم يتوفر، نستخدم اللون الغالب (Dominant Color)
      // وإذا لم يتوفر أي شيء، نرجع إلى لون افتراضي داكن
      return paletteGenerator.darkMutedColor?.color ??
          paletteGenerator.dominantColor?.color ??
          const Color(0xFF3B3B4F); // لون افتراضي
    } catch (e) {
      // في حالة فشل التحميل أو التحليل، نرجع إلى اللون الافتراضي
      return const Color(0xFF3B3B4F);
    }
  }

  ThemeController themeController = ThemeController();

  @override
  Widget build(BuildContext context) {
    bool isDark = themeController.themeMode == ThemeMode.dark ? true : false;
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsGeometry.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Hey, Ahmad",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(
                          MingCute.notification_fill,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  Container(
                    // height: 100,
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: searchController,
                            onChanged: (value) {
                              setState(() {
                                searchTitle = value;
                              });
                            },
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color.fromARGB(
                                255,
                                255,
                                255,
                                255,
                              ),
                              border: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),
                              prefixIcon: Icon(
                                MingCute.search_3_line,
                                color: const Color.fromARGB(255, 165, 165, 165),
                              ),
                              hintText: "Search",
                              hintStyle: TextStyle(),
                            ),
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        SizedBox(width: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          height: 50,
                          // width: 50,
                          child: IconButton(
                            onPressed: () {
                              // _showCustomBottomSheet(context);
                            },
                            icon: Icon(
                              MingCute.settings_6_line,
                              color: const Color.fromARGB(255, 230, 230, 230),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              height: 450,
              child: FutureBuilder<List<Apartment>>(
                future: fetchApartments(storage.read('auth_token') ?? ''),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // أثناء تحميل البيانات
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text('خطأ في تحميل البيانات: ${snapshot.error}'),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    // في حالة عدم وجود بيانات
                    return const Center(child: Text('لا توجد شقق لعرضها.'));
                  } else {
                    // عرض البيانات
                    final apartments = snapshot.data!;
                    return SizedBox(
                      // color: Colors.amber,
                      // height: 500,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        physics: AlwaysScrollableScrollPhysics(),
                        // physics: const NeverScrollableScrollPhysics(),
                        itemCount: apartments.length,
                        itemBuilder: (context, index) {
                          final apartment = apartments[index];

                          final List<Feature> features = apartment.features;
                          return Container(
                            clipBehavior: Clip.antiAlias,
                            padding: EdgeInsets.symmetric(vertical: 0,horizontal:16),
                            width: MediaQuery.sizeOf(context).width,
                            margin: EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                            ),
                            child: Center(
                              child: Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                BoxShadow(
                                  blurRadius:10,
                                  spreadRadius:2,
                                  offset: Offset(0,3),
                                  color: const Color.fromARGB(131, 0, 0, 0)
                                )
                              ],
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(15),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: AssetImage(
                                            "images/${apartment.imageUrl}",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                        color: Colors.amberAccent,
                                        boxShadow: [
                                          BoxShadow(
                                            blurRadius: 10,
                                            spreadRadius: 3,
                                            offset: Offset(3, 3),
                                            color: const Color.fromARGB(
                                              71,
                                              0,
                                              0,
                                              0,
                                            ),
                                          ),
                                        ],
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: SizedBox(
                                        height: 200,
                                        child: ClipRRect(
                                          child: BackdropFilter(
                                            filter: ImageFilter.blur(
                                              sigmaX: 3,
                                              sigmaY: 3,
                                            ),
                                            child: Container(),
                                          ),
                                        ),
                                      ),
                                    ),
                                    FutureBuilder(
                                      future: getDominantColor(
                                        "images/${apartment.imageUrl}",
                                      ),
                                      builder: (context, snapshot) {
                                        Color overlayColor =
                                            snapshot.data ?? Color(0xff000000);
                                        return Align(
                                          alignment: Alignment.bottomCenter,
                                          child: Container(
                                            height: 300,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                end: Alignment.bottomCenter,
                                                begin: Alignment.topCenter,
                                                colors: [
                                                  const Color.fromARGB(
                                                    0,
                                                    0,
                                                    0,
                                                    0,
                                                  ),
                                                  overlayColor.withOpacity(0.5),
                                                  overlayColor,
                                                  overlayColor,
                                                ],
                                              ),
                                              color: Colors.amber,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        // height: 200,
                                        width: double.infinity,
                                        // color: Colors.red,
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                    vertical: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color.fromARGB(
                                                      255,
                                                      255,
                                                      255,
                                                      255,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.all(
                                                          Radius.circular(10),
                                                        ),
                                                  ),
                                                  child: Text(
                                                    apartment.isAvailable
                                                        ? "Available"
                                                        : "Rented",
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                    vertical: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color.fromARGB(
                                                      70,
                                                      255,
                                                      255,
                                                      255,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.all(
                                                          Radius.circular(5),
                                                        ),
                                                  ),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    spacing: 10,
                                                    children: [
                                                      Icon(
                                                        MingCute.star_fill,
                                                        color: Colors.amber,
                                                        size: 15,
                                                      ),
                                                      Text(
                                                        apartment.averageRating
                                                            .toStringAsFixed(1),
                                                        style: TextStyle(
                                                          color:
                                                              const Color.fromARGB(
                                                                255,
                                                                255,
                                                                255,
                                                                255,
                                                              ),
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  apartment.title,
                                                  style: TextStyle(
                                                    fontSize: 30,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                SizedBox(height: 5),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: Text(
                                                        "${apartment.covariantArea}\n${apartment.city}",
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          color: Colors.white,
                                                          // fontWeight: FontWeight.w400,
                                                        ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 1,
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Text(
                                                            "${apartment.bathrooms}\nrooms",
                                                            textAlign:
                                                                TextAlign.center,
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              color: Colors.white,
                                                              fontWeight:
                                                                  FontWeight.w400,
                                                            ),
                                                          ),
                                                          Container(
                                                            height: 20,
                                                            width: 1,
                                                            color: Colors.grey,
                                                          ),
                                                          Text(
                                                            "${apartment.bathrooms}\nbaths",
                                                            textAlign:
                                                                TextAlign.center,
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              color: Colors.white,
                                                              fontWeight:
                                                                  FontWeight.w400,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(height: 20),
                                                Divider(
                                                  height: 1,
                                                  color: const Color.fromARGB(
                                                    110,
                                                    245,
                                                    245,
                                                    245,
                                                  ),
                                                ),
                                                SizedBox(height: 20),
                                                Text(
                                                  "By WalaAlhalawye 2 day ago",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: const Color.fromARGB(
                                                      255,
                                                      192,
                                                      192,
                                                      192,
                                                    ),
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
