import 'package:flutter/material.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  // ============================================================
  // 📝 داده‌های نمونه برای فیلدها
  // ============================================================
  String _fullName = 'علی رضایی';
  String _brandName = 'شرکت علی';
  String _phone = '۰۹۱۲۳۴۵۶۷۸۹';
  String _bio = 'توسعه‌دهنده فلاتر با ۵ سال تجربه';
  String _domainUrl = 'alirezaei.ir';

  // ============================================================
  // 🚀 متد نمایش مودال با ۵ تا TextField
  // ============================================================
  void _showMultiFieldEditModal(BuildContext context) {
    // کنترلرها
    final TextEditingController fullNameController =
    TextEditingController(text: _fullName);
    final TextEditingController brandNameController =
    TextEditingController(text: _brandName);
    final TextEditingController phoneController =
    TextEditingController(text: _phone);
    final TextEditingController bioController =
    TextEditingController(text: _bio);
    final TextEditingController domainController =
    TextEditingController(text: _domainUrl);

    WoltModalSheet.show<void>(
      context: context,

      // ==========================================================
      // 🎯 Modal Type Builder - ریسپانسیو
      // ==========================================================
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;

        if (width < 524) {
          // 📱 موبایل: Bottom Sheet
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          // 📟 تبلت و دسکتاپ: Dialog
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },

      // ==========================================================
      // 📄 صفحات مودال
      // ==========================================================
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            // ✅ کنترل کیبورد
            resizeToAvoidBottomInset: true,

            // 🎨 Hero Image
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Icons.edit, size: 48, color: Colors.blue),
              ),
            ),

            // 📌 Page Title
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش اطلاعات',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // 🔙 دکمه بستن
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),

            // 📝 محتوای اصلی - ۵ تا TextField
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // ---------- فیلد ۱: نام کامل ----------
                        _buildTextField(
                          controller: fullNameController,
                          label: 'نام کامل',
                          icon: Icons.person,
                          hint: 'نام و نام خانوادگی',
                        ),
                        const SizedBox(height: 16),

                        // ---------- فیلد ۲: نام برند ----------
                        _buildTextField(
                          controller: brandNameController,
                          label: 'نام برند',
                          icon: Icons.business,
                          hint: 'نام برند خود را وارد کنید',
                        ),
                        const SizedBox(height: 16),

                        // ---------- فیلد ۳: شماره تماس ----------
                        _buildTextField(
                          controller: phoneController,
                          label: 'شماره تماس',
                          icon: Icons.phone,
                          hint: '۰۹۱۲۳۴۵۶۷۸۹',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),

                        // ---------- فیلد ۴: بیوگرافی (چندخطی) ----------
                        _buildTextField(
                          controller: bioController,
                          label: 'بیوگرافی',
                          icon: Icons.description,
                          hint: 'درباره خودتان بنویسید...',
                          maxLines: 3,
                          maxLength: 800,
                        ),
                        const SizedBox(height: 16),

                        // ---------- فیلد ۵: آدرس دامنه ----------
                        _buildTextField(
                          controller: domainController,
                          label: 'آدرس دامنه',
                          icon: Icons.language,
                          hint: 'مثال: mysite.com',
                        ),
                        const SizedBox(height: 16),

                        // ---------- دکمه ذخیره ----------
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              // بستن مودال
                              Navigator.of(modalSheetContext).pop();

                              // دریافت مقادیر
                              final newFullName =
                              fullNameController.text.trim();
                              final newBrandName =
                              brandNameController.text.trim();
                              final newPhone = phoneController.text.trim();
                              final newBio = bioController.text.trim();
                              final newDomain = domainController.text.trim();

                              // اعتبارسنجی
                              if (newFullName.isEmpty) {
                                _showSnackbar(
                                  context,
                                  'خطا',
                                  'لطفاً نام کامل را وارد کنید',
                                  isError: true,
                                );
                                return;
                              }
                              if (newPhone.isEmpty) {
                                _showSnackbar(
                                  context,
                                  'خطا',
                                  'لطفاً شماره تماس را وارد کنید',
                                  isError: true,
                                );
                                return;
                              }

                              // ذخیره همه فیلدها
                              setState(() {
                                _fullName = newFullName;
                                _brandName = newBrandName;
                                _phone = newPhone;
                                _bio = newBio;
                                _domainUrl = newDomain;
                              });

                              _showSnackbar(
                                context,
                                'موفقیت',
                                'همه اطلاعات با موفقیت به‌روزرسانی شد',
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: const Text(
                              '💾 ذخیره همه تغییرات',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // ============================================================
  // 🧩 ویجت TextField قابل استفاده مجدد
  // ============================================================
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.blue),
            hintText: hint,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            counterText: maxLength != null ? null : '',
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  // ============================================================
  // 📱 متد Snackbar
  // ============================================================
  void _showSnackbar(BuildContext context, String title, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // 🏗️ Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('ویرایش پروفایل'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // نمایش اطلاعات فعلی
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📋 اطلاعات فعلی',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        _infoRow('👤 نام کامل', _fullName),
                        _infoRow('🏢 نام برند', _brandName),
                        _infoRow('📱 شماره تماس', _phone),
                        _infoRow('📝 بیوگرافی', _bio),
                        _infoRow('🌐 آدرس دامنه', _domainUrl),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // دکمه ویرایش
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _showMultiFieldEditModal(context),
                    icon: const Icon(Icons.edit, size: 24),
                    label: const Text(
                      'ویرایش اطلاعات',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 🧩 ویجت نمایش هر ردیف اطلاعات
  // ============================================================
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}