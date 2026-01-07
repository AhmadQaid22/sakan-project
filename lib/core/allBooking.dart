import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:sakan/moduls/booking.dart';
import 'package:sakan/providers/themeController.dart';
import 'package:shimmer/shimmer.dart';

class MyOrder extends StatefulWidget {
  const MyOrder({super.key , required this.userId});
  final int userId;

  @override
  State<MyOrder> createState() => _BookingspageState();
}

class _BookingspageState extends State<MyOrder> {
  Future<List<Booking>> fetchUserBookings() async {
    var userToken = storage.read("auth_token");
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/ownerBookings'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);

      return jsonList
          .map((json) => Booking.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load bookings');
    }
  }

  Future<void> canclelBooking(String userToken, int id) async {
    print("cancelling  ..... ");
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/api/bookings/$id/cancel'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
      body: jsonEncode({}),
    );

    if (response.statusCode == 200) {
      initState;
      print("cancelling Saccess  /??///");
    } else {
      print("cancelling failed ===== ");
      throw Exception('Failed to load bookings');
    }
  }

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

  GetStorage storage = GetStorage();
  ThemeController themeController = ThemeController();

  @override
  void initState() {
    fetchUserBookings();
    super.initState();
  }

  int calculateDaysBetween(DateTime from, DateTime to) {
    final difference = to.difference(from).inDays;
    return difference;
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = themeController.themeMode == ThemeMode.dark ? true : false;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: Navigator.of(context).pop,
            icon: Icon(MingCute.left_line),
          ),
          backgroundColor: isDark ? Color(0xff121212) : Colors.grey[100],
          title: Text(
            'My Bookings',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? Color.fromARGB(255, 255, 255, 255)
                  : Colors.deepPurpleAccent,
            ),
          ),
        ),
        backgroundColor: isDark ? Color(0xff121212) : Colors.grey[100],
        body: SafeArea(
          child: FutureBuilder(
            future: fetchUserBookings(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('No bookings found.'));
              } else {
                final bookings = snapshot.data!;
                return ListView.builder(
                  padding: EdgeInsets.all(10),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return BookingCard(
                      title: booking.apartment.title,
                      location:
                          "${booking.apartment.covariantArea}, ${booking.apartment.city}",
                      price:
                          (calculateDaysBetween(
                                    booking.startDate,
                                    booking.endDate,
                                  ) *
                                  booking.apartment.price)
                              .toString(),
                      status: booking.status,
                      imagePath: booking.apartment.imageUrl,
                    );
                  },
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

Future<List<Color>> getDominantColor(String imagePath) async {
  // لاستخدام Image.asset، يجب توفير AssetImage
  final ImageProvider imageProvider = NetworkImage(imagePath);

  try {
    final PaletteGenerator paletteGenerator =
        await PaletteGenerator.fromImageProvider(
          imageProvider,
          maximumColorCount: 20,
        );

    Color? darkColor = paletteGenerator.darkMutedColor?.color;
    Color? lightColor = paletteGenerator.lightVibrantColor?.color;

    return [darkColor ?? Colors.black, lightColor ?? Colors.white];
  } catch (e) {
    return [const Color(0xFF3B3B4F)];
  }
}

class BookingCard extends StatelessWidget {
  final String title;
  final String location;
  final String price;
  final String status;
  final String imagePath;

  const BookingCard({
    required this.title,
    required this.location,
    required this.price,
    required this.status,
    required this.imagePath,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getDominantColor("http://10.0.2.2:8000/storage/$imagePath"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Shimmer(
            gradient: LinearGradient(
              colors: [
                Colors.grey.shade300,
                Colors.grey.shade100,
                Colors.grey.shade300,
              ],
              begin: Alignment(-1.0, -0.3),
              end: Alignment(1.0, 0.3),
              stops: [0.4, 0.5, 0.6],
            ),
            child: Card(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(22)),
                ),
                height: 134,
              ),
            ),
          );

          //  Center(
          //   child: Container(
          //     height: 134,
          //     margin: EdgeInsets.only(bottom: 10),
          //     decoration: BoxDecoration(
          //       borderRadius: BorderRadius.all(Radius.circular(22)),
          //       color: Colors.blueGrey,
          //     ),
          //   ),
          // );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No bookings found.'));
        } else {
          final Color overLayColor =
              snapshot.data?.first ?? Color.fromARGB(255, 9, 32, 0);
          final Color titleColor =
              snapshot.data?[1] ?? Color.fromARGB(255, 9, 32, 0);
          return Card(
            elevation: 1,
            color: overLayColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                      // image: DecorationImage(
                      //   image: NetworkImage(
                      //     "http://10.0.2.2:8000/storage/${imagePath}",
                      //   ),
                      //   fit: BoxFit.cover,
                      // ),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: "http://10.0.2.2:8000/storage/$imagePath",
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          CircularProgressIndicator(),
                      errorWidget: (context, url, error) => Icon(Icons.error),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: SizedBox(
                      height: 110,
                      // color: Colors.amber,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: titleColor,
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  MingCute.delete_2_line,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                onPressed: () {},
                              ),
                            ],
                          ),
                          Text(
                            location,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    textAlign: TextAlign.end,
                                    '\$$price ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.amber,
                                    ),
                                  ),
                                  const Text(
                                    '/mo',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 20),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                    255,
                                    252,
                                    241,
                                    208,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: Colors.amber[800],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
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
          );
        }
      },
    );
  }
}
