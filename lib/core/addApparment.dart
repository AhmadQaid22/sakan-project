import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:sakan/moduls/city.dart';

List<City> cityData = [
  City(name: "", cities: []),
  City(
    name: "Damascus",
    cities: ["", "Mazzie", "Damascus", "Al-Midan", "Kafar Souseh", "Baramkeh"],
  ),
  City(
    name: "Homs",
    cities: ["", "Homs", "Al-Waer", "Al-Masharqa", "Al-Qusour", "Al Khalidia"],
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

List<City> gat = [
  City(name: "Apartment", cities: []),
  City(name: "Villa", cities: []),
];

List<String> governorateNamesList = cityData
    .map((governorate) => governorate.name)
    .toList();

String _selectedCov = "Damascus";
String _selectedCity = "";

class AddPropertyPage extends StatefulWidget {
  const AddPropertyPage({super.key, required this.userId});
  final int userId;

  @override
  _AddPropertyPageState createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  String selectedCategory = "Apartment";

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController bedsController = TextEditingController();
  final TextEditingController bathsController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  File? _image; // لتخزين الصورة المختارة
  final picker = ImagePicker();
  GetStorage storage = GetStorage();
  // 1. دالة اختيار الصورة

  Future getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
  }

  // String bearerToken = storage.read("auth_token");

Future uploadApartment() async {
  if (_image == null) return;

  var uri = Uri.parse("http://10.0.2.2:8000/api/apartments/add");

  var request = http.MultipartRequest('POST', uri);
  
  // إضافة الهيدرز (تأكد من إزالة Content-Type من هنا لأن MultipartRequest يضيفها تلقائياً)
  request.headers.addAll({
    'Accept': 'application/json',
    'Authorization': 'Bearer ${storage.read("auth_token")}',
  });

  // إضافة الحقول النصية فقط
  request.fields.addAll({
    'owner_id': widget.userId.toString(),
    'title': titleController.text,
    'description': descController.text,
    'number_of_paths': bathsController.text,
    'number_of_beds': bedsController.text,
    'sqft': areaController.text,
    'price': priceController.text,
    'is_available': "1",
    'city': _selectedCity,
    'category': selectedCategory,
    'averageRating': '0.0',
    'district': _selectedCov,
  });

  // حذف السطر التالي لأنه يرسل مسار الجهاز المحلي كنص للداتابيز وهذا خطأ
  // request.fields['image_url'] = _image!.path; // اِمسح هذا السطر

  // إضافة ملف الصورة بشكل صحيح
  request.files.add(
    await http.MultipartFile.fromPath(
      'image_url', // يجب أن يطابق الاسم في Laravel
      _image!.path,
    ),
  );

  try {
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");
    
    if (response.statusCode == 201) {
       print("تم الحفظ بنجاح والمسار الآن صحيح في السيرفر!");
    }
  } catch (e) {
    print("خطأ في الاتصال: $e");
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.grey[100],

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(MingCute.left_line),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsetsGeometry.symmetric(vertical: 3, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: "Title",
                      labelStyle: TextStyle(fontSize: 14),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                  ),

                  SizedBox(height: 15),

                  TextField(
                    controller: descController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: "Description",
                      labelStyle: TextStyle(fontSize: 14),
                      filled: true,
                      fillColor: Colors.white,
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                  ),

                  SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: bedsController,
                          keyboardType: TextInputType.number,

                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.bed),
                            labelText: "Beds",
                            labelStyle: TextStyle(fontSize: 10),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: bathsController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.bathtub),
                            labelText: "Baths",
                            labelStyle: TextStyle(fontSize: 10),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: areaController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.edit_square),
                            labelStyle: TextStyle(fontSize: 10),
                            labelText: "Sq. Feet",
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.numberWithOptions(),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.location_searching_rounded),
                      labelText: "price",
                      labelStyle: TextStyle(fontSize: 12),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                    value: _selectedCov,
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
                        setState(() {
                          _selectedCov = newValue;
                        });
                      }
                    },
                  ),
                  SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                    value: cityData
                        .firstWhere((c) => c.name == _selectedCov)
                        .cities
                        .last,
                    isExpanded: true,
                    items: cityData
                        .firstWhere((c) => c.name == _selectedCov)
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
                        setState(() {
                          _selectedCity = newValue;
                        });
                      }
                    },
                  ),
                  SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                    value: selectedCategory,
                    isExpanded: true,
                    items: gat
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e.name,
                            child: Text(e.name),
                          ),
                        )
                        .toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedCity = newValue;
                        });
                      }
                    },
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      getImage();
                    },
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: _image != null
                          ? Image.file(_image!, fit: BoxFit.cover)
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add, color: Colors.blueGrey),
                                Text(
                                  "Add Photo",
                                  style: TextStyle(color: Colors.blueGrey),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    uploadApartment();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFedc747),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text("Submit", style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
