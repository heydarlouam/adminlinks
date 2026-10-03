/// ⚙️ تنظیمات ثابتِ شبکهٔ برنامه.
///
/// تمام آدرس‌ها و کلیدهای عمومی در این یک جا جمع شده‌اند تا بعداً
/// (مثلاً برای محیط‌های dev/prod) به‌راحتی قابل تغییر باشند.
class ApiConfig {
  ApiConfig._();

  /// آدرس پروژهٔ Supabase (همان کانفیگ `main.dart`).
  static const String supabaseUrl = 'https://rzkhudutsavbbdzkrpsr.supabase.co';

  /// کلید عمومی (publishable) Supabase.
  static const String supabaseAnonKey =
      'sb_publishable_rUvGJLJFJMDh2wpyfcRRdA_wVrPFtKe';

  /// Edge Function پروژهٔ دیگر برای دریافت اطلاعات پنل کاربر.
  static const String profileBucketUrl =
      'https://pvexkrjvpluqrsqhtxkq.supabase.co/functions/v1/get-profile-bucket';

  /// Edge Function آپلود عکس به فضای ابری Arvan.
  static const String uploadApiUrl =
      'https://pjoxrnfxmelbkvlrnrdt.supabase.co/functions/v1/Upload_Api';

  /// باکت پیش‌فرض Supabase Storage.
  static const String storageBucket = 'images';

  /// نام Edge Function ثبت‌نام کاربر.
  static const String functionRegisterUser = 'register-user';
}
