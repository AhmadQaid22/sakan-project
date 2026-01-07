import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:sakan/view/sakanHomePage.dart';

const String kBaseUrl = 'http://10.0.2.2:8000/api';

class DocumentUploadService {
  Future<String> uploadUserFiles({
    required File?
    profilePictureFile, // جعلناها اختيارية في حال أراد رفع واحدة فقط
    required File? idCardPictureFile,
    required String token, // التوكن ضروري جداً الآن
  }) async {
    try {
      var uri = Uri.parse('$kBaseUrl/update-images');
      var request = http.MultipartRequest('POST', uri);

      // 1. أهم خطوة: إضافة التوكن في الهيدر
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'multipart/form-data',
      });

      // 2. إضافة صورة البروفايل (إذا وجدت)
      if (profilePictureFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile_image', // هذا الاسم يجب أن يطابق الكود في Laravel Controller
            profilePictureFile.path,
          ),
        );
      }

      // 3. إضافة صورة الهوية (إذا وجدت)
      if (idCardPictureFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'id_card_image',
            idCardPictureFile.path,
          ),
        );
      }

      // إرسال الطلب
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        
        return 'Success: ${response.body}';
      } else {
        // طباعة سبب الخطأ بوضوح
        return 'Error ${response.statusCode}: ${response.body}';
      }
    } catch (e) {
      return 'Exception: $e';
    }
  }
}

class ImageUploadScreen extends StatefulWidget {
  const ImageUploadScreen({super.key});

  @override
  State<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  // متغيرات لتخزين الملفات المختارة
  File? _profileImage;
  File? _idCardImage;
  bool _isLoading = false;
  String _uploadStatus = '';

  final picker = ImagePicker();
  final int _currentUserId = 5; // مثال: يجب استبدال هذا بمعرف المستخدم الفعلي

  // دالة موحدة لاختيار صورة
  Future<void> _pickImage(bool isProfile) async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    setState(() {
      if (pickedFile != null) {
        if (isProfile) {
          _profileImage = File(pickedFile.path);
        } else {
          _idCardImage = File(pickedFile.path);
        }
      }
    });
  }

  // دالة الرفع الرئيسية
  Future<void> _handleUpload(BuildContext context) async {
    if (_profileImage == null || _idCardImage == null) {
      setState(() {
        _uploadStatus = 'الرجاء اختيار صورتي البروفايل والبطاقة أولاً.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _uploadStatus = 'جاري الرفع...';
    });

    final service = DocumentUploadService();

    GetStorage storage = GetStorage();
    BuildContext context;

    String result = await service.uploadUserFiles(
      profilePictureFile: _profileImage!,
      idCardPictureFile: _idCardImage!,
      token: storage.read("auth_token"),
    );
    // .whenComplete((){
    //    Navigator.pushAndRemoveUntil(
    //                         this.context,
    //                         MaterialPageRoute(
    //                           builder: (context) => NavigationScreen(),
    //                         ),
    //                         ModalRoute.withName('/'),
    //                       );
    // });
    setState(() {
      _isLoading = false;
      _uploadStatus = result.contains('Success')
          ? 'تم الرفع بنجاح! تحقق من السيرفر المحلي.'
          : 'فشل الرفع: $result';
    });
  }

  // دالة لعرض الصورة المختارة (أو مكان فارغ)
  Widget _imagePreview(File? imageFile, String label) {
    return Column(
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
          ),
          child: imageFile != null
              ? Image.file(imageFile, fit: BoxFit.cover)
              : Center(
                  child: Text(
                    'لم يتم الاختيار',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('رفع صور المستخدم والمستندات')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // عرض الصور المختارة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _imagePreview(_profileImage, 'صورة البروفايل'),
                  _imagePreview(_idCardImage, 'صورة البطاقة'),
                ],
              ),
              const SizedBox(height: 30),

              // زر اختيار صورة البروفايل
              ElevatedButton.icon(
                onPressed: _isLoading ? null : () => _pickImage(true),
                icon: const Icon(Icons.person),
                label: Text(
                  _profileImage == null
                      ? 'اختر صورة البروفايل'
                      : 'تغيير صورة البروفايل',
                ),
              ),
              const SizedBox(height: 10),

              // زر اختيار صورة البطاقة
              ElevatedButton.icon(
                onPressed: _isLoading ? null : () => _pickImage(false),
                icon: const Icon(Icons.credit_card),
                label: Text(
                  _idCardImage == null
                      ? 'اختر صورة البطاقة'
                      : 'تغيير صورة البطاقة',
                ),
              ),
              const SizedBox(height: 30),

              // زر الرفع
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        _handleUpload(context);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'رفع الصورتين إلى السيرفر',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
              ),
              const SizedBox(height: 20),

              // حالة الرفع
              Text(
                _uploadStatus,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _uploadStatus.contains('Success')
                      ? Colors.green
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
