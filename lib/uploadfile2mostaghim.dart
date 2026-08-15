// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'dart:typed_data';
// import 'package:image_picker/image_picker.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ArvanUploadPage extends StatefulWidget {
//   const ArvanUploadPage({super.key});
//
//   @override
//   State<ArvanUploadPage> createState() => _ArvanUploadPageState();
// }
//
// class _ArvanUploadPageState extends State<ArvanUploadPage> {
//   // ==================== TextField Controllers ====================
//   final TextEditingController _accessKeyController = TextEditingController();
//   final TextEditingController _secretKeyController = TextEditingController();
//   final TextEditingController _bucketController = TextEditingController();
//   final TextEditingController _regionController = TextEditingController();
//   final TextEditingController _endpointController = TextEditingController();
//   final TextEditingController _serverUrlController = TextEditingController();
//
//   // ==================== State Variables ====================
//   bool _isLoading = false;
//   bool _isLoadingData = true;
//   String _uploadStatus = '';
//   String _uploadedFileUrl = '';
//   Uint8List? _selectedImageBytes;
//   String? _selectedImageName;
//   String? _selectedImageMimeType;
//
//   // ==================== SharedPreferences Keys ====================
//   static const String KEY_ACCESS_KEY = 'arvan_access_key';
//   static const String KEY_SECRET_KEY = 'arvan_secret_key';
//   static const String KEY_BUCKET = 'arvan_bucket';
//   static const String KEY_REGION = 'arvan_region';
//   static const String KEY_ENDPOINT = 'arvan_endpoint';
//   static const String KEY_SERVER_URL = 'arvan_server_url';
//
//   // ==================== Init ====================
//   @override
//   void initState() {
//     super.initState();
//     _loadSavedData();
//   }
//
//   // ==================== Load Saved Data ====================
//   Future<void> _loadSavedData() async {
//     setState(() => _isLoadingData = true);
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       setState(() {
//         _accessKeyController.text = prefs.getString(KEY_ACCESS_KEY) ?? '';
//         _secretKeyController.text = prefs.getString(KEY_SECRET_KEY) ?? '';
//         _bucketController.text = prefs.getString(KEY_BUCKET) ?? '';
//         _regionController.text = prefs.getString(KEY_REGION) ?? '';
//         _endpointController.text = prefs.getString(KEY_ENDPOINT) ?? '';
//         _serverUrlController.text = prefs.getString(KEY_SERVER_URL) ?? 'http://localhost:4000';
//         _isLoadingData = false;
//       });
//     } catch (e) {
//       setState(() => _isLoadingData = false);
//     }
//   }
//
//   // ==================== Save Data ====================
//   Future<void> _saveData() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString(KEY_ACCESS_KEY, _accessKeyController.text.trim());
//       await prefs.setString(KEY_SECRET_KEY, _secretKeyController.text.trim());
//       await prefs.setString(KEY_BUCKET, _bucketController.text.trim());
//       await prefs.setString(KEY_REGION, _regionController.text.trim());
//       await prefs.setString(KEY_ENDPOINT, _endpointController.text.trim());
//       await prefs.setString(KEY_SERVER_URL, _serverUrlController.text.trim());
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('✅ اطلاعات ذخیره شد'), backgroundColor: Colors.green),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('❌ خطا: $e'), backgroundColor: Colors.red),
//       );
//     }
//   }
//
//   // ==================== Clear Saved Data ====================
//   Future<void> _clearSavedData() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove(KEY_ACCESS_KEY);
//       await prefs.remove(KEY_SECRET_KEY);
//       await prefs.remove(KEY_BUCKET);
//       await prefs.remove(KEY_REGION);
//       await prefs.remove(KEY_ENDPOINT);
//       await prefs.remove(KEY_SERVER_URL);
//
//       setState(() {
//         _accessKeyController.clear();
//         _secretKeyController.clear();
//         _bucketController.clear();
//         _regionController.clear();
//         _endpointController.clear();
//         _serverUrlController.clear();
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('✅ اطلاعات پاک شد'), backgroundColor: Colors.orange),
//       );
//     } catch (e) {
//       print('❌ خطا: $e');
//     }
//   }
//
//   // ==================== Pick Image ====================
//   Future<void> _pickImage() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(
//         source: ImageSource.gallery,
//         maxWidth: 1920,
//         maxHeight: 1080,
//         imageQuality: 80,
//       );
//       if (image == null) return;
//
//       final bytes = await image.readAsBytes();
//       final name = image.name;
//       final mimeType = _getMimeType(name);
//
//       setState(() {
//         _selectedImageBytes = bytes;
//         _selectedImageName = name;
//         _selectedImageMimeType = mimeType;
//         _uploadStatus = '';
//         _uploadedFileUrl = '';
//       });
//     } catch (e) {
//       setState(() => _uploadStatus = '❌ خطا در انتخاب تصویر: $e');
//     }
//   }
//
//   // ==================== Get Mime Type ====================
//   String _getMimeType(String fileName) {
//     final extension = fileName.split('.').last.toLowerCase();
//     switch (extension) {
//       case 'jpg': case 'jpeg': return 'image/jpeg';
//       case 'png': return 'image/png';
//       case 'gif': return 'image/gif';
//       case 'webp': return 'image/webp';
//       case 'pdf': return 'application/pdf';
//       default: return 'application/octet-stream';
//     }
//   }
//
//   // ==================== Upload File ====================
//   Future<void> _uploadFile() async {
//     if (_selectedImageBytes == null) {
//       setState(() => _uploadStatus = '❌ لطفاً یک تصویر انتخاب کنید');
//       return;
//     }
//
//     if (_accessKeyController.text.isEmpty ||
//         _secretKeyController.text.isEmpty ||
//         _bucketController.text.isEmpty ||
//         _regionController.text.isEmpty ||
//         _endpointController.text.isEmpty) {
//       setState(() => _uploadStatus = '❌ لطفاً تمام فیلدهای اجباری را پر کنید');
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//       _uploadStatus = '⏳ در حال دریافت لینک آپلود...';
//     });
//
//     try {
//       await _saveData();
//
//       final accessKey = _accessKeyController.text.trim();
//       final secretKey = _secretKeyController.text.trim();
//       final bucket = _bucketController.text.trim();
//       final region = _regionController.text.trim();
//       final endpoint = _endpointController.text.trim();
//       final serverUrl = _serverUrlController.text.trim();
//
//       // استفاده از زمان به جای uuid برای نام فایل
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final safeFileName = _selectedImageName!.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
//       final fileName = '$timestamp-$safeFileName';
//
//       // ========== ۱. دریافت لینک آپلود از سرور ==========
//       final dio = Dio(BaseOptions(
//         connectTimeout: const Duration(seconds: 30),
//         receiveTimeout: const Duration(seconds: 30),
//       ));
//
//       final response = await dio.post(
//         '$serverUrl/api/get-upload-url',
//         data: {
//           'fileName': fileName,
//           'mimeType': _selectedImageMimeType,
//           'accessKey': accessKey,
//           'secretKey': secretKey,
//           'bucket': bucket,
//           'region': region,
//           'endpoint': endpoint,
//         },
//       );
//
//       print('📥 Response: ${response.data}');
//
//       if (response.statusCode != 200 || response.data['ok'] != true) {
//         setState(() {
//           _isLoading = false;
//           _uploadStatus = '❌ خطا: ${response.data['message'] ?? 'Unknown error'}';
//         });
//         return;
//       }
//
//       final uploadUrl = response.data['data']['uploadUrl'];
//       final publicUrl = response.data['data']['publicUrl'];
//
//       setState(() {
//         _uploadStatus = '⏳ در حال آپلود...';
//       });
//
//       // ========== ۲. آپلود فایل ==========
//       // ✅ مهم: هدر x-amz-acl رو اضافه کن!
//       final uploadDio = Dio(BaseOptions(
//         headers: {
//           'Content-Type': _selectedImageMimeType!,
//           'x-amz-acl': 'public-read', // ← این خیلی مهمه!
//         },
//         responseType: ResponseType.plain,
//         connectTimeout: const Duration(minutes: 5),
//         receiveTimeout: const Duration(minutes: 5),
//       ));
//
//       final uploadResponse = await uploadDio.put(
//         uploadUrl,
//         data: _selectedImageBytes!,
//       );
//
//       print('📥 Upload Status: ${uploadResponse.statusCode}');
//
//       if (uploadResponse.statusCode == 200) {
//         setState(() {
//           _isLoading = false;
//           _uploadStatus = '✅ آپلود با موفقیت انجام شد!';
//           _uploadedFileUrl = publicUrl;
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ فایل با موفقیت آپلود شد'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         setState(() {
//           _isLoading = false;
//           _uploadStatus = '❌ خطا: ${uploadResponse.statusCode}\n${uploadResponse.data}';
//         });
//       }
//     } catch (e) {
//       print('❌ خطا: $e');
//       setState(() {
//         _isLoading = false;
//         _uploadStatus = '❌ خطا: $e';
//       });
//     }
//   }
//
//   // ==================== Copy to Clipboard ====================
//   void _copyToClipboard() {
//     // برای Web از html.window استفاده کن
//     if (_uploadedFileUrl.isNotEmpty) {
//       // html.window.navigator.clipboard?.writeText(_uploadedFileUrl);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('✅ لینک کپی شد')),
//       );
//     }
//   }
//
//   // ==================== UI ====================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('آپلود به آرون'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.save),
//             onPressed: _saveData,
//             tooltip: 'ذخیره اطلاعات',
//           ),
//           IconButton(
//             icon: const Icon(Icons.delete_outline),
//             onPressed: _clearSavedData,
//             tooltip: 'پاک کردن اطلاعات',
//           ),
//         ],
//       ),
//       body: _isLoadingData
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ===== انتخاب تصویر =====
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     GestureDetector(
//                       onTap: _pickImage,
//                       child: Container(
//                         height: 150,
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade200,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: Colors.grey.shade300),
//                         ),
//                         child: _selectedImageBytes != null
//                             ? Image.memory(
//                           _selectedImageBytes!,
//                           fit: BoxFit.cover,
//                         )
//                             : Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(Icons.add_photo_alternate,
//                                 size: 48, color: Colors.grey.shade600),
//                             const SizedBox(height: 8),
//                             Text('برای انتخاب تصویر کلیک کنید',
//                                 style: TextStyle(color: Colors.grey.shade600)),
//                           ],
//                         ),
//                       ),
//                     ),
//                     if (_selectedImageName != null)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 8),
//                         child: Text(
//                           '📄 $_selectedImageName',
//                           style: const TextStyle(fontSize: 14),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//
//             // ===== اطلاعات Arvan =====
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         const Text(
//                           '🔑 اطلاعات Arvan Storage',
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                         ),
//                         const Spacer(),
//                         TextButton.icon(
//                           onPressed: _saveData,
//                           icon: const Icon(Icons.save, size: 18),
//                           label: const Text('ذخیره'),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//
//                     _buildTextField(
//                       controller: _serverUrlController,
//                       label: 'آدرس سرور',
//                       hint: 'http://localhost:4000',
//                     ),
//                     const SizedBox(height: 8),
//
//                     _buildTextField(
//                       controller: _accessKeyController,
//                       label: 'Access Key *',
//                       hint: 'accessKey',
//                     ),
//                     const SizedBox(height: 8),
//
//                     _buildTextField(
//                       controller: _secretKeyController,
//                       label: 'Secret Key *',
//                       hint: 'secretKey',
//                       obscure: true,
//                     ),
//                     const SizedBox(height: 8),
//
//                     _buildTextField(
//                       controller: _bucketController,
//                       label: 'Bucket *',
//                       hint: 'tmlinks',
//                     ),
//                     const SizedBox(height: 8),
//
//                     _buildTextField(
//                       controller: _regionController,
//                       label: 'Region *',
//                       hint: 'ir-central1',
//                     ),
//                     const SizedBox(height: 8),
//
//                     _buildTextField(
//                       controller: _endpointController,
//                       label: 'Endpoint *',
//                       hint: 'https://hot.ir-central1.arvanstorage.ir',
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//
//             // ===== دکمه آپلود =====
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isLoading ? null : _uploadFile,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? const SizedBox(
//                   width: 24,
//                   height: 24,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 )
//                     : const Text(
//                   '📤 آپلود فایل',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//
//             // ===== وضعیت =====
//             if (_uploadStatus.isNotEmpty)
//               Card(
//                 color: _uploadStatus.contains('✅')
//                     ? Colors.green.shade50
//                     : _uploadStatus.contains('❌')
//                     ? Colors.red.shade50
//                     : Colors.blue.shade50,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Text(
//                     _uploadStatus,
//                     style: TextStyle(
//                       color: _uploadStatus.contains('✅')
//                           ? Colors.green.shade800
//                           : _uploadStatus.contains('❌')
//                           ? Colors.red.shade800
//                           : Colors.blue.shade800,
//                     ),
//                   ),
//                 ),
//               ),
//
//             // ===== لینک فایل =====
//             if (_uploadedFileUrl.isNotEmpty)
//               Card(
//                 color: Colors.blue.shade50,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         '🔗 لینک عمومی فایل:',
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 8),
//                       SelectableText(
//                         _uploadedFileUrl,
//                         style: const TextStyle(color: Colors.blue),
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           ElevatedButton.icon(
//                             onPressed: _copyToClipboard,
//                             icon: const Icon(Icons.copy, size: 16),
//                             label: const Text('کپی لینک'),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.blue.shade100,
//                               foregroundColor: Colors.blue.shade900,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           ElevatedButton.icon(
//                             onPressed: () {
//                               // باز کردن لینک در مرورگر
//                               // html.window.open(_uploadedFileUrl, '_blank');
//                             },
//                             icon: const Icon(Icons.open_in_browser, size: 16),
//                             label: const Text('باز کردن'),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.green.shade100,
//                               foregroundColor: Colors.green.shade900,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     bool obscure = false,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       ),
//     );
//   }
// }
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Arvan Upload',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: const ArvanUploadPage(),
//     );
//   }
// }