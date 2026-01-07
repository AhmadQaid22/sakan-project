import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan/core/notifactionPage.dart';
import 'package:sakan/moduls/Apertment.dart';
import 'package:sakan/moduls/feature.dart';
import 'package:sakan/providers/themeController.dart';
import 'package:sakan/screens/%D9%90ApartmentDetails.dart' hide MingCute;

class Homepagescreen extends StatefulWidget {
  const Homepagescreen({super.key});

  @override
  State<Homepagescreen> createState() => _HomepagescreenState();
}

const String apiUrl = 'http://10.0.2.2:8000/api/apartments';

class _HomepagescreenState extends State<Homepagescreen> {
  final List<String> properties = ["All", "Villa", "Apartment", "petHouse"];
  String selectedSpec = "All";

  bool isLoading = false;

  // Future<List<String>> _preloadImages() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //   final List<String> imagePaths = aparts.map((ap) => ap.imageUrl).toList();
  //   for (String path in imagePaths) {
  //     await precacheImage(AssetImage(path), context);
  //   }
  //   setState(() {
  //     isLoading = false;
  //   });
  //   return imagePaths;
  // }

  // @override
  // void initState() {
  //   // _preloadImages();
  //   super.initState();
  // }

  GetStorage storage = GetStorage();

  List<Apartment> apartments = [];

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

          print("+++++++++++++++=================++++++++++++++++");
          print(apartmentsJson);
          print("+++++++++++++++=================++++++++++++++++");

          // تحويل وإرجاع القائمة. دالة fromJson هي من ستستخرج الميزات.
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

  @override
  void initState() {
    // _fetchProducts();
    print(" =============      =================         =========");
    fetchApartments(storage.read('auth_token') ?? '');
    super.initState();
  }

  ThemeController themeController = ThemeController();

  @override
  Widget build(BuildContext context) {
    bool isDark = themeController.themeMode == ThemeMode.dark;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: isDark ? Color(0xff121212) : Colors.grey[100],
        body: SafeArea(
          child: isLoading
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // color: Colors.amber,
                                  child: Row(
                                    children: [
                                      Icon(
                                        MingCute.location_line,
                                        size: 15,
                                        color: isDark
                                            ? const Color.fromARGB(
                                                255,
                                                255,
                                                255,
                                                255,
                                              )
                                            : Colors.grey,
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        "mazzei , Damascus",
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  "Al Anwar Estate",
                                  style: TextStyle(
                                    fontSize: 25,
                                    color: isDark
                                        ? Color.fromARGB(255, 79, 131, 223)
                                        : Color.fromARGB(255, 34, 101, 219),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                // Text("${apartments[0].features.length}")
                              ],
                            ),
                            Container(
                              alignment: Alignment.center,
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  width: 1,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(50),
                                ),
                              ),
                              child: Stack(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              NotificationsPage(),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      MingCute.notification_line,
                                      color: isDark
                                          ? Colors.grey
                                          : const Color.fromARGB(
                                              255,
                                              35,
                                              35,
                                              35,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 10,
                                    top: 10,
                                    child: Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 0.5,
                                        ),
                                        color: Color.fromARGB(255, 255, 32, 32),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(50),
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
                      const Divider(color: Colors.grey),
                      Container(
                        // color: Colors.redAccent,
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: const BoxDecoration(
                            // color: Colors.black,
                            // border: Border.all(),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          height: 200,
                          child: Stack(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.blueGrey,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.blueGrey,
                                        image: DecorationImage(
                                          image: AssetImage(
                                            "images/homeWelcome.jpg",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Opacity(
                                opacity: 0.5,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    backgroundBlendMode: BlendMode.colorBurn,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Find Your Dream\nHome today",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    // SizedBox(height: 5,),
                                    const Text(
                                      "Search among thousands of properties\navailable for you",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    MaterialButton(
                                      color: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadiusGeometry.all(
                                          const Radius.circular(10),
                                        ),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          themeController.toggleTheme();
                                        });
                                      },
                                      child: const Text("start searching"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Property Type",
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 50,
                              // ✅ تم حذف Expanded غير الضرورية من هنا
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
                                        shape: const WidgetStatePropertyAll(
                                          RoundedRectangleBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(10),
                                            ),
                                          ),
                                        ),
                                        elevation: const WidgetStatePropertyAll(
                                          0,
                                        ),
                                        backgroundColor: WidgetStatePropertyAll(
                                          isDark
                                              ? Color.fromARGB(255, 83, 83, 83)
                                              : Colors.white,
                                        ),
                                      ),
                                      onPressed: () {
                                        if (kDebugMode) {
                                          print(properties[index]);
                                          setState(() {
                                            selectedSpec = properties[index];
                                          });
                                        }
                                      },
                                      child: Text(
                                        properties[index],
                                        style: TextStyle(
                                          color: isDark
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
                      SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Featured Listings", // العنوان الجديد
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),

                            FutureBuilder<List<Apartment>>(
                              future: fetchApartments(
                                storage.read('auth_token') ?? '',
                              ),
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
                                  return ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: apartments.length,
                                    itemBuilder: (context, index) {
                                      final apartment = apartments[index];
                                      final List<Feature> features =
                                          apartment.features;
                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ApartmentDetails(
                                                    apartment: apartment,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(10),
                                          margin: const EdgeInsets.only(
                                            bottom: 15,
                                          ),
                                          // height: 360, // ارتفاع البطاقة، يمكنك ضبطه
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Color(0xff1e1e1e)
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: isDark
                                                    ? const Color.fromARGB(
                                                        255,
                                                        255,
                                                        255,
                                                        255,
                                                      ).withOpacity(0.1)
                                                    : Colors.grey.withOpacity(
                                                        0.5,
                                                      ),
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
                                                      clipBehavior:
                                                          Clip.antiAlias,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                10,
                                                              ),
                                                            ),
                                                        // border: Border.all(),
                                                      ),
                                                      child: Container(
                                                        height: 230,
                                                        width: double.infinity,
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

                                                      //  Container(
                                                      //   decoration: BoxDecoration(
                                                      //     image: DecorationImage(
                                                      //       image:
                                                      //       fit: BoxFit.cover,
                                                      //     ),
                                                      //   ),
                                                      // ),
                                                    ),
                                                    Positioned(
                                                      top: 5,
                                                      left: 5,
                                                      child: Container(
                                                        alignment:
                                                            Alignment.center,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical: 0,
                                                              horizontal: 10,
                                                            ),
                                                        height: 25,
                                                        decoration: BoxDecoration(
                                                          color: Colors
                                                              .deepPurpleAccent,
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                Radius.circular(
                                                                  20,
                                                                ),
                                                              ),
                                                        ),
                                                        child: Text(
                                                          "FEATURED",
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      right: 5,
                                                      bottom: 5,
                                                      child: Container(
                                                        alignment:
                                                            Alignment.center,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical: 0,
                                                              horizontal: 10,
                                                            ),
                                                        height: 25,
                                                        decoration: BoxDecoration(
                                                          color:
                                                              const Color.fromARGB(
                                                                123,
                                                                253,
                                                                253,
                                                                253,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                Radius.circular(
                                                                  10,
                                                                ),
                                                              ),
                                                        ),
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              MingCute
                                                                  .star_fill,
                                                              color: Colors
                                                                  .yellowAccent,
                                                              size: 15,
                                                            ),
                                                            SizedBox(width: 5),
                                                            Text(
                                                              apartment
                                                                  .averageRating
                                                                  .toStringAsFixed(
                                                                    1,
                                                                  ),
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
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
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        MingCute.location_line,
                                                        size: 12,
                                                        color: isDark
                                                            ? Colors.white
                                                            : Colors.black54,
                                                      ),
                                                      SizedBox(width: 5),
                                                      Text(
                                                        "${apartment.covariantArea}, ${apartment.city}",
                                                        style: TextStyle(
                                                          color: isDark
                                                              ? Colors.white
                                                              : Colors.black54,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 20),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            MingCute.bed_2_line,
                                                            size: 15,
                                                            color: isDark
                                                                ? Colors.white
                                                                : Colors
                                                                      .black54,
                                                          ),
                                                          SizedBox(width: 5),
                                                          Text(
                                                            "${apartment.bedrooms}",
                                                            style: TextStyle(
                                                              color: isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                        .black54,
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
                                                                : Colors
                                                                      .black54,
                                                          ),
                                                          SizedBox(width: 5),
                                                          Text(
                                                            "${apartment.bathrooms}",
                                                            style: TextStyle(
                                                              color: isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                        .black54,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .square_foot_outlined,
                                                            size: 15,
                                                            color: isDark
                                                                ? Colors.white
                                                                : Colors
                                                                      .black54,
                                                          ),
                                                          SizedBox(width: 5),
                                                          Text(
                                                            "${apartment.sqft} sqrt",
                                                            style: TextStyle(
                                                              color: isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                        .black54,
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
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text.rich(
                                                        TextSpan(
                                                          text:
                                                              "\$${apartment.price} ",
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: isDark
                                                                ? Color(
                                                                    0xffBB86FC,
                                                                  )
                                                                : Colors
                                                                      .deepPurpleAccent,
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text: "/mo",
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                color:
                                                                    Colors.grey,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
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
                                                                      ? Colors
                                                                            .white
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
                                                                  : Colors
                                                                        .white,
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
      ),
    );
  }
}
