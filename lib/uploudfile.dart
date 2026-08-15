// // lib/main.dart
// import 'dart:async';
// import 'dart:convert';
// import 'dart:html' as html;
// import 'dart:typed_data';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/foundation.dart' as universal_html;
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:universal_html/html.dart' as universal_html;
//
// // ============================================
// // مدل‌های داده
// // ============================================
//
// class ArvanConfig {
//   final String accessKey;
//   final String secretKey;
//   final String bucket;
//   final String region;
//   final String endpoint;
//   final String? publicBaseUrl;
//
//   ArvanConfig({
//     required this.accessKey,
//     required this.secretKey,
//     required this.bucket,
//     required this.region,
//     required this.endpoint,
//     this.publicBaseUrl,
//   });
//
//   Map<String, dynamic> toJson() => {
//     'accessKey': accessKey,
//     'secretKey': secretKey,
//     'bucket': bucket,
//     'region': region,
//     'endpoint': endpoint,
//     'publicBaseUrl': publicBaseUrl,
//   };
//
//   Map<String, dynamic> toMap() => {
//     'accessKey': accessKey,
//     'secretKey': secretKey,
//     'bucket': bucket,
//     'region': region,
//     'endpoint': endpoint,
//     'publicBaseUrl': publicBaseUrl,
//   };
//
//   factory ArvanConfig.fromJson(Map<String, dynamic> json) => ArvanConfig(
//     accessKey: json['accessKey'] ?? '',
//     secretKey: json['secretKey'] ?? '',
//     bucket: json['bucket'] ?? '',
//     region: json['region'] ?? 'ir-thr-at1',
//     endpoint: json['endpoint'] ?? '',
//     publicBaseUrl: json['publicBaseUrl'],
//   );
// }
//
// class UploadResponse {
//   final bool ok;
//   final String? uploadUrl;
//   final String? publicUrl;
//   final String? key;
//   final int? expiresIn;
//   final String? message;
//
//   UploadResponse({
//     required this.ok,
//     this.uploadUrl,
//     this.publicUrl,
//     this.key,
//     this.expiresIn,
//     this.message,
//   });
//
//   factory UploadResponse.fromJson(Map<String, dynamic> json) => UploadResponse(
//     ok: json['ok'] ?? false,
//     uploadUrl: json['data']?['uploadUrl'] ?? json['uploadUrl'],
//     publicUrl: json['data']?['publicUrl'] ?? json['publicUrl'],
//     key: json['data']?['key'] ?? json['key'],
//     expiresIn: json['data']?['expiresIn'] ?? json['expiresIn'],
//     message: json['message'],
//   );
// }
//
// // ============================================
// // سرویس‌ها
// // ============================================
//
// class StorageService {
//   static const String _configKey = 'arvan_config';
//
//   Future<bool> saveArvanConfig(ArvanConfig config) async {
//     try {
//       print('📝 Saving config...');
//       final prefs = await SharedPreferences.getInstance();
//       final jsonString = jsonEncode(config.toMap());
//       final result = await prefs.setString(_configKey, jsonString);
//       print('✅ Config saved: $result');
//       return result;
//     } catch (e) {
//       print('❌ Error saving config: $e');
//       return false;
//     }
//   }
//
//   Future<ArvanConfig?> getArvanConfig() async {
//     try {
//       print('📖 Reading config...');
//       final prefs = await SharedPreferences.getInstance();
//       final jsonString = prefs.getString(_configKey);
//       if (jsonString == null) {
//         print('⚠️ No config found');
//         return null;
//       }
//       final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
//       final config = ArvanConfig.fromJson(jsonMap);
//       print('✅ Config loaded: ${config.bucket}');
//       return config;
//     } catch (e) {
//       print('❌ Error reading config: $e');
//       return null;
//     }
//   }
//
//   Future<bool> clearArvanConfig() async {
//     try {
//       print('🗑️ Clearing config...');
//       final prefs = await SharedPreferences.getInstance();
//       return await prefs.remove(_configKey);
//     } catch (e) {
//       print('❌ Error clearing config: $e');
//       return false;
//     }
//   }
//
//   Future<bool> hasConfig() async {
//     final config = await getArvanConfig();
//     return config != null;
//   }
// }
//
// class ArvanApiService {
//   static const String baseUrl = 'http://localhost:4000';
//
//   Future<UploadResponse> getUploadUrl({
//     required String fileName,
//     required String mimeType,
//     required String folder,
//     required ArvanConfig config,
//   }) async {
//     try {
//       print('📤 Getting upload URL for: $fileName');
//       print('📤 Config: bucket=${config.bucket}, endpoint=${config.endpoint}');
//
//       final body = jsonEncode({
//         'fileName': fileName,
//         'mimeType': mimeType,
//         'folder': folder,
//         ...config.toJson(),
//       });
//
//       print('📤 Request body: $body');
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/api/arvan/get-upload-url'),
//         headers: {'Content-Type': 'application/json'},
//         body: body,
//       );
//
//       print('📥 Response status: ${response.statusCode}');
//       print('📥 Response body: ${response.body}');
//
//       final data = jsonDecode(response.body);
//
//       if (response.statusCode != 200) {
//         print('❌ Error response: ${data['message']}');
//         return UploadResponse(
//           ok: false,
//           message: data['message'] ?? 'خطا در دریافت لینک آپلود',
//         );
//       }
//
//       return UploadResponse.fromJson(data);
//     } catch (e) {
//       print('❌ Error getting upload URL: $e');
//       return UploadResponse(
//         ok: false,
//         message: 'خطا در ارتباط با سرور: $e',
//       );
//     }
//   }
//
//   Future<bool> validateConfig(ArvanConfig config) async {
//     try {
//       print('🔍 Validating config...');
//       final response = await http.post(
//         Uri.parse('$baseUrl/api/arvan/bucket-info'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(config.toJson()),
//       );
//
//       print('🔍 Validation response: ${response.statusCode}');
//       print('🔍 Validation body: ${response.body}');
//
//       final data = jsonDecode(response.body);
//       return data['ok'] ?? false;
//     } catch (e) {
//       print('❌ Error validating config: $e');
//       return false;
//     }
//   }
// }
//
// // ============================================
// // سرویس آپلود - ساده شده با پرینت
// // ============================================
//
// class UploadService {
//   static Future<bool> uploadFile({
//     required String uploadUrl,
//     required universal_html.File file,
//     required String mimeType,
//     required Function(double progress) onProgress,
//   }) async {
//     try {
//       print('⬆️ ===== STARTING UPLOAD =====');
//       print('⬆️ File: ${file.name}');
//       print('⬆️ Size: ${file.size} bytes');
//       print('⬆️ Type: $mimeType');
//
//       // ۱. خواندن فایل
//       print('📖 Step 1: Reading file...');
//       final reader = universal_html.FileReader();
//       reader.readAsArrayBuffer(file);
//       await reader.onLoad.first;
//
//       final result = reader.result;
//       print('📖 Result type: ${result.runtimeType}');
//
//       // ۲. تبدیل به Uint8List
//       print('🔄 Step 2: Converting to bytes...');
//       Uint8List bytes;
//       if (result is universal_html.Uint8List) {
//         bytes = Uint8List.fromList(result);
//       } else if (result is List<int>) {
//         bytes = Uint8List.fromList(result);
//       } else {
//         throw Exception('Unknown result type: ${result.runtimeType}');
//       }
//       print('📦 Bytes length: ${bytes.length}');
//
//       // ۳. آماده‌سازی درخواست
//       print('🌐 Step 3: Preparing request...');
//       print('🌐 URL: $uploadUrl');
//
//       final request = http.MultipartRequest('PUT', Uri.parse(uploadUrl));
//       request.headers['Content-Type'] = mimeType;
//
//       // ۴. اضافه کردن فایل
//       print('📎 Step 4: Adding file to request...');
//       request.files.add(
//         http.MultipartFile.fromBytes(
//           'file',
//           bytes,
//           filename: file.name,
//           contentType: http.MediaType.parse(mimeType),
//         ),
//       );
//
//       // ۵. ارسال
//       print('📤 Step 5: Sending request...');
//       final streamedResponse = await request.send();
//       print('📤 Request sent, waiting for response...');
//
//       // ۶. پیگیری پیشرفت
//       int uploaded = 0;
//       final total = bytes.length;
//
//       await for (var chunk in streamedResponse.stream) {
//         uploaded += chunk.length;
//         final progress = (uploaded / total) * 100;
//         print('📊 Progress: ${progress.toStringAsFixed(1)}% (${uploaded}/$total)');
//         onProgress(progress.clamp(0, 100));
//       }
//
//       // ۷. دریافت پاسخ
//       print('📥 Step 7: Getting response...');
//       final response = await http.Response.fromStream(streamedResponse);
//
//       print('📥 Response status: ${response.statusCode}');
//       print('📥 Response headers: ${response.headers}');
//       print('📥 Response body: ${response.body}');
//
//       if (response.statusCode == 200 || response.statusCode == 204) {
//         print('✅ UPLOAD SUCCESSFUL!');
//         return true;
//       } else {
//         print('❌ Upload failed with status: ${response.statusCode}');
//         return false;
//       }
//
//     } catch (e, stackTrace) {
//       print('❌ ===== UPLOAD ERROR =====');
//       print('❌ Error: $e');
//       print('❌ Stack trace: $stackTrace');
//       return false;
//     }
//   }
// }
//
// // ============================================
// // صفحه تنظیمات
// // ============================================
//
// class SettingsScreen extends StatefulWidget {
//   const SettingsScreen({super.key});
//
//   @override
//   State<SettingsScreen> createState() => _SettingsScreenState();
// }
//
// class _SettingsScreenState extends State<SettingsScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _storageService = StorageService();
//   final _apiService = ArvanApiService();
//
//   final _accessKeyController = TextEditingController();
//   final _secretKeyController = TextEditingController();
//   final _bucketController = TextEditingController();
//   final _regionController = TextEditingController();
//   final _endpointController = TextEditingController();
//   final _publicBaseUrlController = TextEditingController();
//
//   bool _isLoading = true;
//   bool _hasConfig = false;
//   bool _isValidating = false;
//
//   @override
//   void initState() {
//     super.initState();
//     print('🔧 SettingsScreen init');
//     _loadConfig();
//   }
//
//   Future<void> _loadConfig() async {
//     print('📖 Loading config...');
//     final config = await _storageService.getArvanConfig();
//     setState(() {
//       _isLoading = false;
//       _hasConfig = config != null;
//
//       if (config != null) {
//         print('✅ Config found for bucket: ${config.bucket}');
//         _accessKeyController.text = config.accessKey;
//         _secretKeyController.text = config.secretKey;
//         _bucketController.text = config.bucket;
//         _regionController.text = config.region;
//         _endpointController.text = config.endpoint;
//         _publicBaseUrlController.text = config.publicBaseUrl ?? '';
//       } else {
//         print('⚠️ No config found, setting defaults for testapp');
//         // تنظیم مقادیر پیش‌فرض برای testapp
//         _accessKeyController.text = "6490dcc9-963e-47c6-ad8b-d8fbbbbf6459";
//         _secretKeyController.text = "1ff44c78612c769c61a31a7c13cd97303668e1a6b608fbb9aed6fc05c7ddb627";
//         _bucketController.text = "testapp";
//         _regionController.text = "ir-thr-at1";
//         _endpointController.text = "https://s3.ir-thr-at1.arvanstorage.ir";
//         _publicBaseUrlController.text = "https://testapp.s3-website.ir-thr-at1.arvanstorage.ir";
//       }
//     });
//   }
//
//   Future<void> _saveConfig() async {
//     print('💾 Saving config...');
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isValidating = true);
//
//     final config = ArvanConfig(
//       accessKey: _accessKeyController.text.trim(),
//       secretKey: _secretKeyController.text.trim(),
//       bucket: _bucketController.text.trim(),
//       region: _regionController.text.trim(),
//       endpoint: _endpointController.text.trim(),
//       publicBaseUrl: _publicBaseUrlController.text.trim().isEmpty
//           ? null
//           : _publicBaseUrlController.text.trim(),
//     );
//
//     print('🔍 Validating config with server...');
//     final isValid = await _apiService.validateConfig(config);
//
//     setState(() => _isValidating = false);
//
//     if (!isValid) {
//       print('❌ Config validation failed');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('❌ اطلاعات Arvan نامعتبر است!'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     print('✅ Config validated, saving...');
//     final success = await _storageService.saveArvanConfig(config);
//
//     if (success) {
//       print('✅ Config saved successfully');
//       setState(() => _hasConfig = true);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('✅ اطلاعات با موفقیت ذخیره شد'),
//           backgroundColor: Colors.green,
//         ),
//       );
//       Navigator.pop(context, true);
//     } else {
//       print('❌ Failed to save config');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('❌ خطا در ذخیره اطلاعات'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('تنظیمات Arvan Storage'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 _buildTextField(
//                   controller: _accessKeyController,
//                   label: 'Access Key *',
//                   hint: 'Access Key',
//                   icon: Icons.key,
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   controller: _secretKeyController,
//                   label: 'Secret Key *',
//                   hint: 'Secret Key',
//                   obscureText: true,
//                   icon: Icons.lock,
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   controller: _bucketController,
//                   label: 'Bucket Name *',
//                   hint: 'testapp',
//                   icon: Icons.folder,
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   controller: _endpointController,
//                   label: 'Endpoint *',
//                   hint: 'https://s3.ir-thr-at1.arvanstorage.ir',
//                   icon: Icons.link,
//                 ),
//                 const SizedBox(height: 24),
//                 ElevatedButton.icon(
//                   onPressed: _saveConfig,
//                   icon: const Icon(Icons.save),
//                   label: const Text('ذخیره اطلاعات'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue,
//                     foregroundColor: Colors.white,
//                     minimumSize: const Size(double.infinity, 50),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     bool obscureText = false,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         prefixIcon: Icon(icon, color: Colors.blue),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//       ),
//       validator: (value) {
//         if (label.contains('*') && (value == null || value.trim().isEmpty)) {
//           return 'این فیلد الزامی است';
//         }
//         return null;
//       },
//     );
//   }
// }
//
// // ============================================
// // صفحه اصلی - ساده شده
// // ============================================
//
// class UploadScreen extends StatefulWidget {
//   const UploadScreen({super.key});
//
//   @override
//   State<UploadScreen> createState() => _UploadScreenState();
// }
//
// class _UploadScreenState extends State<UploadScreen> {
//   final _apiService = ArvanApiService();
//   final _storageService = StorageService();
//
//   bool _isUploading = false;
//   double _uploadProgress = 0.0;
//   String _selectedFolder = 'uploads';
//   universal_html.File? _selectedFile;
//   String? _uploadedFileUrl;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('آپلود فایل'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.settings),
//             onPressed: () async {
//               await Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => const SettingsScreen()),
//               );
//             },
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             // دکمه انتخاب فایل
//             ElevatedButton.icon(
//               onPressed: _pickFile,
//               icon: const Icon(Icons.attach_file),
//               label: Text(_selectedFile != null ? '📄 ${_selectedFile!.name}' : 'انتخاب فایل'),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // دکمه آپلود
//             ElevatedButton.icon(
//               onPressed: _isUploading || _selectedFile == null ? null : _uploadFile,
//               icon: _isUploading
//                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//                   : const Icon(Icons.upload),
//               label: Text(_isUploading ? 'در حال آپلود...' : 'آپلود فایل'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: _selectedFile != null && !_isUploading ? Colors.green : Colors.grey,
//                 foregroundColor: Colors.white,
//                 minimumSize: const Size(double.infinity, 50),
//               ),
//             ),
//
//             if (_isUploading) ...[
//               const SizedBox(height: 16),
//               LinearProgressIndicator(value: _uploadProgress / 100),
//               const SizedBox(height: 8),
//               Text('${_uploadProgress.toStringAsFixed(1)}%'),
//             ],
//
//             if (_uploadedFileUrl != null) ...[
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.green.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   children: [
//                     const Text('✅ آپلود شد!', style: TextStyle(color: Colors.green)),
//                     const SizedBox(height: 8),
//                     SelectableText(_uploadedFileUrl!, style: const TextStyle(fontSize: 12)),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<void> _pickFile() async {
//     print('📂 Picking file...');
//     final result = await FilePicker.platform.pickFiles(
//       allowMultiple: false,
//       type: FileType.custom,
//       allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'mp4', 'pdf', 'doc', 'docx', 'webp'],
//     );
//
//     if (result != null && result.files.single.bytes != null) {
//       print('📂 File picked: ${result.files.single.name}');
//       final file = universal_html.File(
//         result.files.single.bytes!,
//         result.files.single.name,
//       );
//       setState(() {
//         _selectedFile = file;
//         _uploadedFileUrl = null;
//         _uploadProgress = 0;
//       });
//     } else {
//       print('⚠️ No file picked');
//     }
//   }
//
//   Future<void> _uploadFile() async {
//     print('⬆️ Upload button pressed');
//     if (_selectedFile == null) {
//       print('⚠️ No file selected');
//       return;
//     }
//
//     print('📖 Getting config...');
//     final config = await _storageService.getArvanConfig();
//     if (config == null) {
//       print('❌ No config found');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('❌ لطفاً ابتدا تنظیمات را وارد کنید'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//     print('✅ Config loaded: ${config.bucket}');
//
//     setState(() {
//       _isUploading = true;
//       _uploadProgress = 0.0;
//     });
//
//     try {
//       final fileName = _selectedFile!.name;
//       final mimeType = _getMimeType(fileName);
//       print('📄 File: $fileName, Type: $mimeType');
//
//       print('📤 Getting upload URL...');
//       final response = await _apiService.getUploadUrl(
//         fileName: fileName,
//         mimeType: mimeType,
//         folder: _selectedFolder,
//         config: config,
//       );
//
//       if (!response.ok) {
//         print('❌ Failed to get upload URL: ${response.message}');
//         throw Exception(response.message ?? 'خطا در دریافت لینک آپلود');
//       }
//       print('✅ Upload URL received: ${response.uploadUrl}');
//
//       print('⬆️ Uploading file...');
//       final uploadSuccess = await UploadService.uploadFile(
//         uploadUrl: response.uploadUrl!,
//         file: _selectedFile!,
//         mimeType: mimeType,
//         onProgress: (progress) {
//           setState(() {
//             _uploadProgress = progress;
//           });
//         },
//       );
//
//       if (uploadSuccess) {
//         print('✅ Upload successful!');
//         setState(() {
//           _uploadedFileUrl = response.publicUrl;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ فایل با موفقیت آپلود شد!'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         print('❌ Upload failed');
//         throw Exception('خطا در آپلود فایل');
//       }
//
//     } catch (e) {
//       print('❌ Upload error: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('❌ خطا: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         _isUploading = false;
//         if (_uploadProgress < 100) {
//           _uploadProgress = 0.0;
//         }
//       });
//     }
//   }
//
//   String _getMimeType(String fileName) {
//     final extension = fileName.split('.').last.toLowerCase();
//     switch (extension) {
//       case 'jpg':
//       case 'jpeg':
//         return 'image/jpeg';
//       case 'png':
//         return 'image/png';
//       case 'gif':
//         return 'image/gif';
//       case 'webp':
//         return 'image/webp';
//       case 'mp4':
//         return 'video/mp4';
//       case 'pdf':
//         return 'application/pdf';
//       default:
//         return 'application/octet-stream';
//     }
//   }
// }
//
// // ============================================
// // اجرای اصلی
// // ============================================
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await SharedPreferences.getInstance();
//   print('🚀 App started');
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Arvan Uploader',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
//         useMaterial3: true,
//       ),
//       home: const UploadScreen(),
//     );
//   }
// }