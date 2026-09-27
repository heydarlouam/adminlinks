import 'dart:typed_data';
import 'dart:html' as html; // 🔴 برای انتخاب عکس در وب

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

// ============================================================
// ⚙️ تنظیمات
// ============================================================
const String kClientId =
    '740204309604-9tu4jsdpo31km16m9043bpl6m8180b3a.apps.googleusercontent.com';

// اختیاری: پوشه‌ای که فایل‌ها در آن ذخیره می‌شوند (null = ریشه درایو)
const String? kFolderId = null;

// ============================================================
// 🚀 اپلیکیشن
// ============================================================
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'پنل ادمین',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Tahoma',
      ),
      home: const AdminPage(),
    );
  }
}

// ============================================================
// 🖥️ صفحه اصلی
// ============================================================
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _drive = _DriveService();

  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  String? _fileId;
  String? _directLink;

  // ------------------------------------------------------------
  // ورود
  // ------------------------------------------------------------
  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final ok = await _drive.signIn();

    setState(() {
      _isLoading = false;
      _isError = !ok;
      _statusMessage = ok ? '✅ وارد شدید' : '❌ ورود ناموفق';
    });
  }

  // ------------------------------------------------------------
  // خروج
  // ------------------------------------------------------------
  Future<void> _signOut() async {
    await _drive.signOut();
    setState(() {
      _fileId = null;
      _directLink = null;
      _statusMessage = 'از حساب خارج شدید';
      _isError = false;
    });
  }

  // ------------------------------------------------------------
  // 🆕 انتخاب عکس با dart:html (مطمئن‌ترین روش در وب)
  // ------------------------------------------------------------
  Future<Uint8List?> _pickImageBytes() async {
    final input = html.FileUploadInputElement()..accept = 'image/*';
    input.style.display = 'none';
    html.document.body!.append(input);
    input.click();

    try {
      await input.onChange.first;
      final files = input.files;
      if (files == null || files.isEmpty) return null;

      final file = files.first;
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      return Uint8List.fromList(reader.result as List<int>);
    } finally {
      input.remove();
    }
  }

  // ------------------------------------------------------------
  // آپلود
  // ------------------------------------------------------------
  Future<void> _upload() async {
    // ۱) انتخاب فایل
    final bytes = await _pickImageBytes();
    if (bytes == null || bytes.isEmpty) return;

    setState(() {
      _isLoading = true;
      _statusMessage = 'در حال آپلود...';
      _isError = false;
    });

    // ۲) ساخت نام فایل
    final fileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';

    // ۳) آپلود
    final id = await _drive.upload(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'image/jpeg',
    );

    if (id == null) {
      setState(() {
        _isLoading = false;
        _isError = true;
        _statusMessage = '❌ آپلود ناموفق';
      });
      return;
    }

    // ۴) حذف عکس قبلی (اگر وجود داشت)
    if (_fileId != null) {
      await _drive.delete(_fileId!);
    }

    // ۵) به‌روزرسانی UI
    setState(() {
      _isLoading = false;
      _fileId = id;
      _directLink = _drive.getCdnLink(id);
      _statusMessage = '✅ آپلود موفق';
      _isError = false;
    });
  }

  // ------------------------------------------------------------
  // حذف
  // ------------------------------------------------------------
  Future<void> _delete() async {
    if (_fileId == null) return;

    setState(() {
      _isLoading = true;
      _statusMessage = 'در حال حذف...';
      _isError = false;
    });

    final ok = await _drive.delete(_fileId!);

    setState(() {
      _isLoading = false;
      if (ok) {
        _fileId = null;
        _directLink = null;
        _statusMessage = '✅ حذف موفق';
        _isError = false;
      } else {
        _statusMessage = '❌ حذف ناموفق';
        _isError = true;
      }
    });
  }

  // ------------------------------------------------------------
  // Build
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final signedIn = _drive.isSignedIn;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('پنل مدیریت عکس‌ها'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          actions: [
            if (signedIn)
              IconButton(
                tooltip: 'خروج',
                icon: const Icon(Icons.logout),
                onPressed: _isLoading ? null : _signOut,
              ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // وضعیت
                  if (_statusMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: _isError
                            ? Colors.red.shade50
                            : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _isError ? Colors.red : Colors.green,
                        ),
                      ),
                      child: Text(
                        _statusMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _isError
                              ? Colors.red.shade900
                              : Colors.green.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  // دکمه ورود
                  if (!signedIn)
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _signIn,
                      icon: const Icon(Icons.login),
                      label: const Text('ورود با گوگل'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  // پنل ادمین
                  if (signedIn) ...[
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'آپلود عکس جدید',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _isLoading ? null : _upload,
                              icon: const Icon(Icons.upload_file),
                              label: const Text('انتخاب و آپلود عکس'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // نمایش لینک و پیش‌نمایش
                    if (_directLink != null) ...[
                      const SizedBox(height: 20),
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                '🔗 لینک مستقیم (CDN):',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: SelectableText(
                                  _directLink!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                '🖼️ پیش‌نمایش:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  _directLink!,
                                  height: 220,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return const SizedBox(
                                      height: 220,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stack) {
                                    return Container(
                                      height: 220,
                                      color: Colors.grey.shade200,
                                      alignment: Alignment.center,
                                      child: const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.broken_image,
                                            size: 48,
                                            color: Colors.grey,
                                          ),
                                          SizedBox(height: 8),
                                          Text('خطا در بارگذاری عکس'),
                                          SizedBox(height: 4),
                                          Text(
                                            '(ممکن است فایل عمومی نباشد)',
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: _isLoading ? null : _delete,
                                icon: const Icon(Icons.delete_forever),
                                label: const Text('حذف این عکس'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  backgroundColor: Colors.red.shade700,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],

                  if (_isLoading) ...[
                    const SizedBox(height: 24),
                    const Center(child: CircularProgressIndicator()),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ☁️ سرویس گوگل درایو
// ============================================================
class _DriveService {
  late final GoogleSignIn _googleSignIn;

  GoogleSignInAccount? _user;

  _DriveService() {
    _googleSignIn = GoogleSignIn(
      clientId: kClientId,
      scopes: ['https://www.googleapis.com/auth/drive.file'],
    );
  }

  bool get isSignedIn => _user != null;

  // ------------------------------------------------------------
  // ورود
  // ------------------------------------------------------------
  Future<bool> signIn() async {
    try {
      _user = await _googleSignIn.signIn();
      return _user != null;
    } catch (e) {
      print('SignIn error: $e');
      return false;
    }
  }

  // ------------------------------------------------------------
  // خروج
  // ------------------------------------------------------------
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    _user = null;
  }

  // ------------------------------------------------------------
  // دریافت توکن
  // ------------------------------------------------------------
  Future<String?> _token() async {
    if (_user == null) return null;
    final auth = await _user!.authentication;
    return auth.accessToken;
  }

  // ------------------------------------------------------------
  // 🆕 آپلود (Uint8List به جای PlatformFile)
  // ------------------------------------------------------------
  Future<String?> upload({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final token = await _token();
    if (token == null) return null;

    try {
      final client = _AuthClient(token);
      final api = drive.DriveApi(client);

      final metadata = drive.File()
        ..name = fileName
        ..parents = kFolderId != null ? [kFolderId!] : null;

      final media = drive.Media(
        Stream.fromIterable([bytes]),
        bytes.length,
        contentType: mimeType,
      );

      final created = await api.files.create(metadata, uploadMedia: media);
      final id = created.id;
      if (id == null) return null;

      // 🔓 عمومی کردن فایل تا لینک CDN کار کنه
      // 🔓 عمومی کردن فایل تا لینک CDN کار کنه
      try {
        await api.permissions.create(
          drive.Permission()
            ..role = 'reader'
            ..type = 'anyone',
          id, // 👈 fileId را به عنوان پارامتر دوم (positional) بگذار
        );
      } catch (e) {
        print('Permission error (CDN may not work): $e');
      }

      return id;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  // ------------------------------------------------------------
  // حذف دائمی
  // ------------------------------------------------------------
  Future<bool> delete(String fileId) async {
    final token = await _token();
    if (token == null) return false;

    try {
      final api = drive.DriveApi(_AuthClient(token));
      await api.files.delete(fileId);
      return true;
    } catch (e) {
      print('Delete error: $e');
      return false;
    }
  }

  // ------------------------------------------------------------
  // لینک CDN
  // ------------------------------------------------------------
  String getCdnLink(String fileId) =>
      'https://lh3.googleusercontent.com/d/$fileId';
}

// ============================================================
// 🔐 کلاینت HTTP با توکن
// ============================================================
class _AuthClient extends http.BaseClient {
  final String _token;
  final http.Client _inner = http.Client();

  _AuthClient(this._token);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _inner.send(request);
  }
}
