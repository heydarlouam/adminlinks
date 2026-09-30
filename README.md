# adminlinks

پنل مدیریت (Admin Panel) پلتفرم **tmlinks** — ساخته‌شده با **Flutter Web**.

## 🧱 تکنولوژی‌ها

| بخش | مورد استفاده |
| --- | --- |
| فریم‌ورک | Flutter (SDK `^3.10.9`) — تارگت اصلی **Web** |
| بک‌اند | Supabase (`supabase_flutter ^2.17.2`) |
| Edge Function | `get-profile-bucket` (دریافت پروفایل + کانفیگ فضای ابری) |
| حافظه محلی | `shared_preferences` (منبع واحد اطلاعات سشن و تنظیمات) |
| تقویم | `shamsi_date` (محاسبه اعتبار حساب با `julianDayNumber`) |
| شبکه | `dio ^5.3.2`، `http ^1.6.0` |
| UI | `wolt_modal_sheet`، `flutter_map`، `fluttericon` (Typicons)، `heic_to_png_jpg` |

## 🎯 امکانات

- **داشبورد**: نمای کلی حساب، نوار پیشرفت اعتبار، همگام‌سازی پروفایل از پنل
- **ثبت‌نام**: ساخت حساب جدید از طریق Edge Function `register-user` (با انتخاب `path_url`)
- **پروفایل**: مدیریت اطلاعات شخصی و برند
- **لینک‌ها**: لینک‌های معمولی، آدرس و لینک‌های کاستوم (اختصاصی)
- **کارت‌های بانکی**، **بنرها**، **مجوزها**، **منوها**، **نمونه‌کارها**
- **ساعات کاری و نوبت‌دهی**
- **مدیریت کاربران** (فقط ادمین): لیست کاربران با جستجو و آمار، و ویرایش دسترسی‌های هر کاربر (`page_type`)
- **آپلود فایل** روی فضای ابری Arvan از طریق Edge Function

## 🔐 کنترل دسترسی (page_type)

دسترسی به بخش‌ها بر اساس فیلد `page_type` پروفایل کنترل می‌شود:

`profile`, `menu`, `portfolio`, `reserve`, `banner`, `license`,
`dedicatedlink`, `link`, `address`, `cardnumber`

- بررسی‌کننده‌ها در `SharedPrefManager` (`lib/admin/service/offline.dart`):
  `hasPageType()` + متدهای `canAccess*`
- گیتینگ منوی کشویی: `_menuItems` در `lib/admin/drawer_menu.dart`
- لینک‌های کاستوم به `dedicatedlink`، آدرس‌ها به `address` و بقیه به `link` نگاشت می‌شوند (`_canAccessType` در `links_screen.dart`)
- بعد از همگام‌سازی پروفایل، منو به‌صورت زنده بازسازی می‌شود (`profileRefreshNotifier`)

### 🧑‍💼 نقش کاربر

نقش کاربر از `app_metadata.role` سشن Supabase خوانده و در `SharedPrefManager.userRole` (کلید `user_role`) ذخیره می‌شود:

- `SharedPrefManager.isAdmin` → آیتم «مدیریت کاربران» در داشبورد نمایش داده می‌شود
- در `refreshProfileFromPanel` رفتار بر اساس نقش متفاوت است: برای **ادمین**، `page_type` همان لیست پنل اعمال می‌شود؛ برای **کاربر عادی**، `page_type` از ردیف پروفایل خودش در DB خوانده و محدود به دسترسی‌های فعلی ادمین می‌شود (چون پنل مشترک است).

### 🔒 قفل منو هنگام همگام‌سازی

هنگام همگام‌سازی اولیه‌ی پروفایل (`profileSyncingNotifier`):

- باز کردن منوی کشویی از هر مسیری (دکمه AppBar، `onMenuPressed`، ...) مسدود می‌شود
- اگر منو باز باشد، بسته می‌شود و آیتم‌های آن غیرقابل انتخاب می‌شوند
- داشبورد به‌جای محتوا، یک **اسکلت شیمر** («در حال دریافت اطلاعات...») نشان می‌دهد تا همگام‌سازی تمام شود

## ⏳ اعتبار حساب

با مقایسه `julianDayNumber` تاریخ شمسی محاسبه می‌شود (بدون مؤلفه زمان):

- `lib/utils/date_utils.dart` — تجزیه و قالب‌بندی تاریخ شمسی
- `lib/utils/expiry_utils.dart` — `computeExpiry()` و `ExpiryStatus`
- `test/expiry_utils_test.dart` — ۸ تست (همگی پاس می‌شوند)

## ☁️ تنظیمات فضای ابری (Arvan)

کانفیگ Arvan دیگر در جدول جداگانه‌ای ذخیره نمی‌شود. مسیر جدید:

1. داشبورد `refreshProfileFromPanel()` را صدا می‌زند
2. Edge Function `get-profile-bucket` پاسخ `{api_bucket, profile}` را برمی‌گرداند
3. بخش `api_bucket` از طریق `SharedPrefManager.saveArvanConfig()` در حافظه محلی ذخیره می‌شود
4. مصرف‌کننده‌ها (بنر، مجوزها، لینک‌ها، آپلود) فقط از حافظه محلی می‌خوانند

## 📁 ساختار پروژه

```
lib/
├── main.dart
├── admin/
│   ├── dashboard.dart          # داشبورد (+ شیمر همگام‌سازی)
│   ├── drawer_menu.dart        # منوی کشویی + کنترل دسترسی صفحات
│   ├── auth_login.dart         # ورود
│   ├── register_screen.dart    # ثبت‌نام
│   ├── profile.dart            # پروفایل
│   ├── card_bank.dart          # کارت‌های بانکی
│   ├── banner.dart             # بنرها
│   ├── CertificatesScreen.dart # مجوزها
│   ├── user_management.dart    # مدیریت کاربران (ادمین)
│   ├── link/                   # لینک‌ها و آدرس‌ها
│   ├── menu_portfolio/         # منوها و نمونه‌کارها
│   ├── workinghours_appointments/  # ساعات کاری و نوبت‌ها
│   └── service/
│       ├── offline.dart        # SharedPrefManager (سشن، اعتبار، نقش، تنظیمات)
│       └── online.dart         # AppwriteService (تمام فراخوانی‌های Supabase)
└── utils/
    ├── date_utils.dart         # تاریخ شمسی
    ├── expiry_utils.dart       # محاسبه اعتبار
    ├── user_avatar.dart        # آواتار کاربر (تصویر + حروف اول نام)
    ├── user_expiry.dart        # وضعیت اعتبار کاربر (کمکی برای لیست کاربران)
    └── shimmer_loading.dart    # افکت شیمر سبک (بدون پکیج خارجی)
```

## 🎨 برندینگ وب (آیکون و اسپلش)

آیکون‌ها و صفحه اسپلش وب توسط دو پکیج dev تولید می‌شوند (کانفیگ در `pubspec.yaml`):

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

| پکیج | خروجی‌ها |
| --- | --- |
| `flutter_launcher_icons` | `web/favicon.png`، `web/icons/Icon-{192,512,maskable-192,maskable-512}.png` |
| `flutter_native_splash` | `web/splash/img/*-{1x..4x}.png` + تزریق `<picture id="splash">` در `web/index.html` |

تصاویر مبدأ (در `assets/image/`):

- `link_tm_luncher.png` — آیکون (پس‌زمینه `#0f1115`)
- `logo_bg_tm_light.png` — لوگوی اسپلش حالت روشن
- `logo_bg_tm_dark.png` — لوگوی اسپلش حالت تاریک
- `brandding.png` — برندینگ پایین اسپلش

## 🚀 اجرا

```bash
flutter pub get
flutter run -d chrome
```

> پروژه از `dart:html` (انتخاب فایل) استفاده می‌کند، بنابراین هنگام بیلد با Wasm هشدار می‌گیرد (بی‌ضرر است). بیلد وب با `--no-wasm-dry-run` انجام می‌شود.

## 🧪 تست

```bash
flutter test test/expiry_utils_test.dart
```

## ⚙️ CI/CD (GitHub Actions)

ورک‌فلو `.github/workflows/deploy.yml` پروژه را روی شاخه `supabase` بیلد کرده و خروجی وب را در فضای ابری **Arvan Object Storage** مستقر می‌کند.

**راه‌اندازی:** `Actions` → `Deploy Profile Web App` → `Run workflow` → این ورودی‌ها:

| ورودی | توضیح |
| --- | --- |
| `payload` | JSON شامل کانفیگ استقرار (کلیدهای زیر) |
| `supabase_url` | آدرس پروژه Supabase (نوشته می‌شود در `lib/main.dart`) |
| `supabase_anon_key` | کلید publishable Supabase (نوشته می‌شود در `lib/main.dart`) |

**کلیدهای `payload`:**

| کلید | کاربرد |
| --- | --- |
| `access_key`، `secret_key` | اعتبار Arvan Object Storage (الزامی برای استقرار) |
| `bucket_endpoint`، `bucket_name` | مقصد استقرار (الزامی برای استقرار) |
| `launcher_icon` | URL آیکون برنامه → جایگزین `assets/image/link_tm_luncher.png` |
| `splash_light` | URL لوگوی اسپلش روشن → جایگزین `assets/image/logo_bg_tm_light.png` |
| `splash_dark` | URL لوگوی اسپلش تاریک → جایگزین `assets/image/logo_bg_tm_dark.png` |
| `canonical_url` | URL کانونیکال (canonical link + og:url + JSON-LD) |
| `seo_title` | `<title>` و `og:title` (پیش‌فرض: `display_name`) |
| `display_name` | نام نمایشی (manifest + JSON-LD + `og:type=profile`) |

> **رفتار در صورت نبود لینک تصویر:** اگر `launcher_icon`/`splash_light`/`splash_dark` خالی یا `null` باشند، فایل ثابت داخل ریپو نگه داشته می‌شود و بیلد متوقف نمی‌شود. اگر URL ارسال شود اما دانلود شکست بخورد، باز هم فایل ثابت نگه داشته می‌شود.

**مراحل ورک‌فلو:** checkout → اعتبارسنجی شاخه → پارس payload → نصب Flutter → `pub get` → دانلود تصاویر (با fallback) → تولید آیکون و اسپلش → تزریق Supabase در `lib/main.dart` → `flutter build web --release --no-wasm-dry-run` → تولید SEO/manifest → اعتبارسنجی بیلد → نصب rclone → پاکسازی + آپلود + `rclone check --one-way` به Arvan.

> **نکته Arvan:** سرویس Arvan گاهی خطای 504 موقت برمی‌گرداند، بنابراین `rclone copy` با `--retries 5 --low-level-retries 20` اجرا می‌شود و در پایان `rclone check --one-way` تأیید می‌کند که همه فایل‌ها آپلود شده‌اند. اگر فایلی جا بیفتد، ورک‌فلو fail می‌شود تا استقرار ناقص به‌عنوان موفق گزارش نشود.

