import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan/core/Request_Page.dart';
import 'package:sakan/moduls/Apertment.dart';
import 'package:sakan/moduls/feature.dart';
import 'package:sakan/providers/themeController.dart';

class ApartmentDetails extends StatefulWidget {
  const ApartmentDetails({super.key, required this.apartment});
  final Apartment apartment;

  @override
  State<ApartmentDetails> createState() => _ApartmentDetailsState();
}

class _ApartmentDetailsState extends State<ApartmentDetails> {
  GetStorage storage = GetStorage();

  Future<Map<String, dynamic>> fetchapartment(int id) async {
    String apiUrl = 'http://10.0.2.2:8000/api/apartments/show/$id';

    String bearerToken = storage.read("auth_token") ?? '';

    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $bearerToken',
    };

    try {
      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        print('تم جلب البيانات بنجاح:');
        print(data);
        return data;
      } else {
        print(
          'فشل في جلب بيانات المستخدم. حالة الاستجابة: ${response.statusCode}',
        );
        print('نص الاستجابة: ${response.body}');
        return {};
      }
    } catch (e) {
      print('حدث خطأ أثناء الاتصال بالخادم: $e');
      return {};
    }
  }

  Future<void> _addToFav(int id, BuildContext context) async {
    var userToken = storage.read("auth_token");
    try {
      final String apiUrl =
          'http://10.0.2.2:8000/api/favorites/AddToFavorite/$id';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },

        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        _fetchFavState(id, context);
      } else {}
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في الاتصال بالشبكة: $e')));
    } finally {}
  }

  final TextEditingController _commentController = TextEditingController();

  Future<void> _review(int apartmentId, int rating, String comment) async {
    var userToken = storage.read("auth_token");
    try {
      final String apiUrl =
          'http://10.0.2.2:8000/api/apartments/$apartmentId/review';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },

        body: jsonEncode({"rating": rating, "comment": comment}),
      );

      if (response.statusCode == 200) {
        print("review sccess  ===   === r  ==");
      } else {
        print("review failed  ====  ====  ===== r === ");
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في الاتصال بالشبكة: $e')));
    } finally {}
  }

  final double _rate = 5;

  void _showBottomSheet(BuildContext context) async {
    double tempRate = _rate;
    showModalBottomSheet<Map<String, dynamic>>(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Review :',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(),
                          Text(
                            "Rate",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          Slider(
                            value: tempRate,
                            min: 0,
                            max: 5,
                            divisions: 5,
                            label: tempRate.toInt().toString(),
                            onChanged: (double newValue) {
                              setStateSheet(() {
                                tempRate = newValue;
                              });
                            },
                          ),
                          Text(
                            "comment :",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          TextFormField(
                            controller: _commentController,
                            onChanged: (value) {},
                            maxLines: 4,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Color.fromARGB(255, 233, 233, 233),
                              border: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),
                              hintStyle: TextStyle(),
                            ),
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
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
                            _review(
                              widget.apartment.id,
                              tempRate.toInt(),
                              _commentController.text,
                            );
                            Navigator.pop(context);
                            setState(() {
                              fetchapartment(widget.apartment.id);
                            });
                          },
                          child: const Text(
                            'Submit',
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
  }

  Future<void> _fetchFavState(int id, BuildContext context) async {
    var userToken = storage.read("auth_token");
    try {
      // استبدل هذا بعنوان الـ API الفعلي الخاص بك
      final String apiUrl = 'http://10.0.2.2:8000/api/favorites/stateOf/$id';

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
      );

      final Map<String, dynamic> data = jsonDecode(response.body);

      // التحقق من حالة الاستجابة
      if (response.statusCode == 200) {
        print("added to fav saccessed ==================");
        if (data['state'] != null) {
          print(data['state']);
          changeState(true);
        } else {
          changeState(false);
        }
        // if (data.isNotEmpty) {
        //   print("is fav    999999");
        // } else {
        //   print("is not fav  999999");
        // }
        print(data);
      } else {
        print("added to fav failed    ==================");
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في الاتصال بالشبكة: $e')));
    } finally {}
  }

  Future<List<Apartment>> fetchApartments(String userToken) async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $userToken',
    };

    final String apiUrl = 'http://10.0.2.2:8000/api/apartments/$userToken';

    try {
      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      switch (response.statusCode) {
        case 200:
          final Map<String, dynamic> data = jsonDecode(response.body);

          // ✨ الوصول إلى مصفوفة الشقق
          final List<dynamic> apartmentsJson =
              data['apartments'] as List<dynamic>? ?? [];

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

  bool isFav = false;

  void changeState(bool value) {
    setState(() {
      isFav = value;
    });
  }

  String id = "";

  @override
  void initState() {
    fetchapartment(widget.apartment.id);
    _fetchFavState(widget.apartment.id, context);
    super.initState();
  }

  ThemeController themeController = ThemeController();

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    bool isDark = themeController.themeMode == ThemeMode.dark ? true : false;
    var userToken = storage.read("auth_token");
    final Size size = mediaQuery.size;
    return FutureBuilder(
      future: fetchapartment(widget.apartment.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Text('خطأ في تحميل البيانات: ${snapshot.error}'),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          // في حالة عدم وجود بيانات
          return const Center(child: Text('لا توجد شقق لعرضها.'));
        } else {
          final Apartment apartment = Apartment.fromJson(
            snapshot.data!['apartments'],
          );
          final List<Feature> features = apartment.features;
          bool isDark = themeController.themeMode == ThemeMode.dark;
          return Scaffold(
            body: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: size.height * 0.50,
                  child: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(
                          "http://10.0.2.2:8000/storage/${apartment.imageUrl}",
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCircularButton(
                        Icons.arrow_back_ios_new,
                        () {
                          Navigator.of(context).pop();
                          print("sdf");
                        },
                        false,
                        Colors.white,
                      ),
                      Row(
                        children: [
                          _buildCircularButton(
                            Icons.share,
                            () {
                              _showBottomSheet(context);
                            },
                            false,
                            Colors.white,
                          ),
                          const SizedBox(width: 15),
                          _buildCircularButton(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            () {
                              _addToFav(apartment.id, context);
                            },
                            true,
                            isFav
                                ? Colors.redAccent
                                : Color.fromARGB(
                                    255,
                                    235,
                                    235,
                                    235,
                                  ).withOpacity(0.3),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: size.height * 0.5,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xff1e1e1e) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // الصف العلوي: التاغ والتقييم
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEBE9FF,
                                  ), // لون خلفية فاتح
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  apartment.category.toUpperCase(),
                                  style: TextStyle(
                                    color: Color(0xFF5B4DFF), // لون بنفسجي
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 20,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    apartment.averageRating.toStringAsFixed(1),
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // العنوان والموقع
                          Text(
                            apartment.title,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: Colors.grey,
                                size: 20,
                              ),
                              SizedBox(width: 5),
                              Text(
                                "${apartment.covariantArea}, ${apartment.city}",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),

                          // أيقونات المواصفات (أسرة، حمام، مساحة)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _FeatureItem(
                                isDark: isDark,
                                icon: Icons.bed_outlined,
                                label: "${apartment.bedrooms} Beds",
                              ),
                              _FeatureItem(
                                isDark: isDark,

                                icon: MingCute.bath_line,
                                label: "${apartment.bathrooms} Baths",
                              ),
                              _FeatureItem(
                                isDark: isDark,

                                icon: Icons.square_foot,
                                label: "${apartment.sqft} sqft",
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Text(
                            "Description",
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            apartment.description,
                            style: TextStyle(
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            height: 200,
                            // color: Colors.amberAccent,
                            child: Wrap(
                              spacing: 8.0,
                              runSpacing: 4.0,
                              children: features
                                  .map(
                                    (feature) => Container(
                                      padding: EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Color(0xFF414141)
                                            : Colors.grey[50],
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        spacing: 10,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            MingCute.check_circle_line,
                                            size: 18,
                                            color: const Color.fromARGB(
                                              255,
                                              78,
                                              147,
                                              0,
                                            ),
                                          ),
                                          Text(
                                            feature.name,
                                            style: TextStyle(
                                              fontSize: 15,
                                              color: isDark
                                                  ? Color.fromARGB(
                                                      255,
                                                      196,
                                                      196,
                                                      196,
                                                    )
                                                  : const Color.fromARGB(
                                                      255,
                                                      73,
                                                      73,
                                                      73,
                                                    ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: isDark ? Color.fromARGB(255, 48, 48, 48) : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Rent per month",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "\$${apartment.price.toInt()}",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5B4DFF),
                            ),
                          ),
                          Text(" /mo", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 250,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RequestPage(
                              apartmentId: apartment.id,
                              totalRent: apartment.price,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5B4DFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        "Book Now",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },

      // 4. الشريط السفلي للحجز (Bottom Bar)
    );
  }
}

Widget _buildCircularButton(
  IconData icon,
  VoidCallback onPressed,
  bool isFAv,
  Color color,
) {
  return ClipOval(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
          color: isFAv
              ? color
              : const Color.fromARGB(
                  255,
                  235,
                  235,
                  235,
                ).withOpacity(0.3), // خلفية شفافة
          shape: BoxShape.circle,
        ),
        child: IconButton(
          highlightColor: const Color.fromARGB(59, 255, 255, 255),
          splashColor: const Color.fromARGB(220, 255, 255, 255),
          style: ButtonStyle(iconSize: WidgetStateProperty.all(30)),
          icon: Icon(icon, color: Colors.white, size: 25),
          onPressed: onPressed,
        ),
      ),
    ),
  );
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _FeatureItem({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? Color(0xFF414141)
                  : const Color.fromARGB(255, 247, 247, 247),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              icon,
              size: 28,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
