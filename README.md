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
- **پروفایل و سئو**: مدیریت اطلاعات شخصی، برند و بهینه‌سازی موتور جستجو
- **لینک‌ها**: لینک‌های معمولی، آدرس و لینک‌های کاستوم (اختصاصی)
- **کارت‌های بانکی**، **بنرها**، **مجوزها**، **منوها**، **نمونه‌کارها**
- **ساعات کاری و نوبت‌دهی**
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
4. مصرف‌کننده‌ها (بنر، مجوزها، لینک‌ها، سئو، آپلود) فقط از حافظه محلی می‌خوانند

## 📁 ساختار پروژه

```
lib/
├── main.dart
├── admin/
│   ├── dashboard.dart          # داشبورد
│   ├── drawer_menu.dart        # منوی کشویی + کنترل دسترسی صفحات
│   ├── auth_login.dart         # ورود
│   ├── profile.dart            # پروفایل
│   ├── seo_profile.dart        # سئو
│   ├── card_bank.dart          # کارت‌های بانکی
│   ├── banner.dart             # بنرها
│   ├── CertificatesScreen.dart # مجوزها
│   ├── link/                   # لینک‌ها و آدرس‌ها
│   ├── menu_portfolio/         # منوها و نمونه‌کارها
│   ├── workinghours_appointments/  # ساعات کاری و نوبت‌ها
│   └── service/
│       ├── offline.dart        # SharedPrefManager (سشن، اعتبار، تنظیمات)
│       └── online.dart         # AppwriteService (تمام فراخوانی‌های Supabase)
└── utils/
    ├── date_utils.dart         # تاریخ شمسی
    └── expiry_utils.dart       # محاسبه اعتبار
```

## 🚀 اجرا

```bash
flutter pub get
flutter run -d chrome
```

## 🧪 تست

```bash
flutter test test/expiry_utils_test.dart
```

