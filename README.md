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
| معماری | `get_it ^8.0.3` + `injectable ^2.3.0` (تزریق وابستگی)، `dartz ^0.10.1` (`Either`)، `json_annotation ^4.8.1`، `equatable ^2.0.5` |

## 🎯 امکانات

- **داشبورد**: نمای کلی حساب، نوار پیشرفت اعتبار، همگام‌سازی پروفایل از پنل
- **کم‌کردن حجم عکس**: فشرده‌سازی تکی یا گروهی با حفظ عرض و ارتفاع اصلی، تنظیم کیفیت و فرمت؛ در حالت گروهی عکس‌ها به ZIP تبدیل می‌شوند و می‌توان عکس‌های انتخاب‌شده را به فهرست اضافه یا جداگانه حذف کرد
- **ثبت‌نام**: ساخت حساب جدید از طریق Edge Function `register-user` (با انتخاب `path_url`)
- **پروفایل**: مدیریت اطلاعات شخصی و برند
- **لینک‌ها**: لینک‌های معمولی، آدرس و لینک‌های کاستوم (اختصاصی)
- **کارت‌های بانکی**، **بنرها**، **مجوزها**، **منوها**، **نمونه‌کارها**
- **ساعات کاری و نوبت‌دهی**
- **مدیریت کاربران** (فقط ادمین): لیست کاربران با جستجو و آمار، و ویرایش دسترسی‌های هر کاربر (`page_type`)
- **آپلود فایل** روی فضای ابری Arvan از طریق Edge Function

### 🧰 باتم شیت / دیالوگ فرم‌ها (WoltModalSheet)

تمام فرم‌های ثبت و ویرایش (کارت بانکی، بنر، مجوزها، لینک‌ها، منوها، نمونه‌کارها، ساعات کاری و **پروفایل**) با `WoltModalSheet.show` پیاده‌سازی شده‌اند:

- روی صفحه‌های باریک (`width < 524`) به‌صورت **باتم شیت** و روی صفحه‌های پهن به‌صورت **دیالوگ مرکزی** (`WoltDialogType`) نمایش داده می‌شوند.
- `SliverWoltModalSheetPage` با `resizeToAvoidBottomInset: true` → هنگام باز شدن کیبورد، شیت بالا می‌آید و فیلدها بالای کیبورد قرار می‌گیرند (رفع مشکل پنهان شدن فیلدها پشت کیبورد در صفحه پروفایل).
- ساختار ثابت هر صفحه: `heroImage` (هدر رنگی با آیکون) + `pageTitle` + دکمه بستن (`trailingNavBarWidget`) + `mainContentSliversBuilder`.
- در صفحه پروفایل، `EditFieldBottomSheet.show(...)` (متد استاتیک روی `EditFieldBottomSheet`) این الگو را برای ویرایش فیلدها استفاده می‌کند؛ نوع فیلد (متن، چندخطی، تلفن، سوییچ، chip تکی/چندگزینه) توسط `EditFieldType` تعیین می‌شود.

## 🔐 کنترل دسترسی (page_type)

دسترسی به بخش‌ها بر اساس فیلد `page_type` پروفایل کنترل می‌شود:

`profile`, `menu`, `portfolio`, `reserve`, `banner`, `license`,
`dedicatedlink`, `link`, `address`, `cardnumber`

- بررسی‌کننده‌ها در `AccessLocalStorage` (`lib/data/datasources/local/access_local_storage.dart`):
  `hasPageType()` + متدهای `canAccess*`
- گیتینگ منوی کشویی: `_menuItems` در `lib/admin/drawer_menu.dart`
- لینک‌های کاستوم به `dedicatedlink`، آدرس‌ها به `address` و بقیه به `link` نگاشت می‌شوند (`_canAccessType` در `links_screen.dart`)
- بعد از همگام‌سازی پروفایل، منو به‌صورت زنده بازسازی می‌شود (`profileRefreshNotifier`)

### 🧑‍💼 نقش کاربر

نقش کاربر از `app_metadata.role` سشن Supabase خوانده و در `RoleLocalStorage.userRole` (کلید `user_role`) ذخیره می‌شود:

- `RoleLocalStorage.isAdmin` → آیتم «مدیریت کاربران» در داشبورد نمایش داده می‌شود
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
- `lib/data/datasources/local/expiry_local_storage.dart` — لایه حافظه: `remainingDays`، `isExpired`، `expiryProgress`، `expireColor`، `expireStatusText`، `expireDateFormatted`
- `test/expiry_utils_test.dart` — ۱۰ تست (همگی پاس می‌شوند)

## ☁️ تنظیمات فضای ابری (Arvan)

کانفیگ Arvan دیگر در جدول جداگانه‌ای ذخیره نمی‌شود. مسیر جدید:

1. داشبورد `refreshProfileFromPanel()` را صدا می‌زند
2. Edge Function `get-profile-bucket` پاسخ `{api_bucket, profile}` را برمی‌گرداند
3. بخش `api_bucket` از طریق `ArvanLocalStorage.saveArvanConfig()` در حافظه محلی ذخیره می‌شود
4. مصرف‌کننده‌ها (بنر، مجوزها، لینک‌ها، آپلود) فقط از حافظه محلی می‌خوانند (`ArvanLocalStorage.hasConfig` برای بررسی تکمیل بودن کانفیگ)

## 🧱 معماری (Clean Architecture + DI)

کد بر اساس لایه‌بندی تمیز (Clean Architecture) سازمان‌دهی شده و وابستگی‌ها با `get_it` + `injectable` تزریق می‌شوند:

```
lib/
├── main.dart                     # نقطه ورود: PrefsHolder.init → configureDependencies → runApp
├── injection.dart                # پیکربندی get_it
├── injection.config.dart         # ⚙️ تولیدشده توسط injectable_generator (هندل نشود)
├── core/
│   ├── network/                  # api_client (NetworkClient)، api_config،
│   │                             #   exceptions، failures، error_handler (guardFuture → Either)
│   └── models/                   # ۱۴ مدل json_serializable (همگی toJson + toMap)
├── data/
│   ├── datasources/
│   │   ├── local/                # حافظه محلی (در ادامه)
│   │   └── remote/               # ۱۲ دیتاسورس راه دور (@LazySingleton)
│   └── repositories/             # ۱۲ ریپازیتوری: کلاس abstract بالا + Impl پایین
├── admin/                        # صفحات UI (هر کدام getIt<XRepository>() صدا می‌زنند)
└── utils/                        # ابزارهای مشترک (تاریخ شمسی، اعتبار، آواتار، شیمر)
```

**نکات:**

- تمام ۱۶ صفحه از `getIt<XRepository>()` استفاده می‌کنند؛ هیچ فراخوانی مستقیمی از `AppwriteService` خارج از `online.dart` وجود ندارد.
- خطاها از طریق `Either<Failure, T>` (dartz) به UI می‌رسند: `.fold()` برای عملیات ایجاد، `.isRight()` برای موفقیت بولی.
- برای بازتولید `injection.config.dart`:

  ```bash
  rm -f lib/injection.config.dart && rm -rf .dart_tool/build
  dart run build_runner build --delete-conflicting-outputs --force-jit
  ```

  > `--force-jit` الزامی است (بیلد هوک `objective_c` با `dart compile aot-snapshot` تداخل دارد).

## 💾 حافظه محلی (SharedPrefManager قدیمی → کلاس‌های تفکیک‌شده)

کلاس یکپارچه `SharedPrefManager` (در `lib/admin/service/offline.dart`) منسوخ و **کاملاً کامنت‌شده** است (فایل نگه داشته شده). به جای آن، ۶ کلاس در `lib/data/datasources/local/` مسئولیت‌ها را تقسیم کرده‌اند و همگی از طریق get_it در دسترس‌اند:

| کلاس | مسئولیت |
| --- | --- |
| `PrefsHolder` | نگهدار استاتیک `SharedPreferences` (قبل از get_it مقداردهی می‌شود) |
| `LocalStorageKeys` | تمام کلیدهای حافظه محلی (۲۹ کلید — منبع واحد) |
| `UserLocalStorage` | سشن کاربر، getterهای کاربر، `currentUser` |
| `RoleLocalStorage` | `userRole`، `isAdmin`، `apiKeyPanel` |
| `AccessLocalStorage` | `userPageType`، `hasPageType()`، ۱۰ getter کنترل دسترسی |
| `ArvanLocalStorage` | کانفیگ Arvan، `hasConfig`، `arvanConfig`، ذخیره/پاکسازی |
| `ExpiryLocalStorage` | `computeExpiry()`، `remainingDays`، `isExpired`، `expiryProgress`، رنگ/متن وضعیت |

`LocalDataSourceImpl` به‌عنوان پیاده‌سازی `LocalDataSource` ثبت شده و تمام متدهایش را به این کلاس‌ها تفویض می‌کند.

## 📁 ساختار پروژه

```
lib/
├── main.dart
├── injection.dart               # پیکربندی get_it
├── injection.config.dart        # ⚙️ تولیدشده (build_runner)
├── core/
│   ├── network/                 # api_client، api_config، error_handler،
│   │                            #   exceptions، failures
│   └── models/                  # ۱۴ مدل + فایل‌های *.g.dart
├── data/
│   ├── datasources/
│   │   ├── local/               # PrefsHolder، UserLocalStorage، RoleLocalStorage،
│   │   │                        #   AccessLocalStorage، ArvanLocalStorage،
│   │   │                        #   ExpiryLocalStorage، LocalDataSource
│   │   └── remote/              # ۱۲ دیتاسورس (auth، user، link، banner، ...)
│   └── repositories/            # ۱۲ ریپازیتوری
├── pages/                       # هر بخش در سه پوشه‌ی bloc/ page/ widgets/
│   ├── appointments/            # نوبت‌ها        → bloc · page/appointments
│   ├── auth/                    # ورود و ثبت‌نام → bloc · page/auth_login · page/register_screen
│   ├── banners/                 # بنرها          → bloc · page/banner · widgets/banner_form
│   ├── cards/                   # کارت‌های بانکی  → bloc · page/card_bank · widgets/card_forms
│   ├── certificates/            # مجوزها         → bloc · page/certificates_screen · widgets/certificate_form
│   ├── dashboard/               # داشبورد        → bloc · page/dashboard
│   ├── global/                  # ابزارهای مشترک: drawer_menu، app_bar، expired_account_guard،
│   │                            #   multi_link_view، multi_links، open_url_*، pick_file،
│   │                            #   uplouad_arvan، uplouad_appwrite + bloc/profile_*
│   ├── links/                   # لینک‌ها و آدرس‌ها → bloc · page/links_screen
│   │                            #   · widgets/link_forms · widgets/address_forms
│   ├── menu/                    # منوها           → bloc(menu + category_item) · page/menu
│   │                            #   · page/category_items · widgets/category_forms · widgets/item_forms
│   ├── portfolio/               # نمونه‌کارها     → bloc · page/portfolio_screen
│   ├── profile/                 # پروفایل         → bloc · page/profile · widgets/edit_field_bottom_sheet
│   ├── service/                 # سرویس‌های زیرساخت
│   │   └── page/
│   │       ├── offline.dart     # ⚰️ SharedPrefManager — منسوخ و کامنت‌شده
│   │       └── online.dart      # AppwriteService (تمام فراخوانی‌های Supabase)
│   ├── users/                   # مدیریت کاربران (ادمین) → bloc · page/user_management
│   │                            #   · widgets/user_detail_screen
│   └── working_hours/           # ساعات کاری      → bloc · page/working_hours
│                                #   · widgets/edit_working_hour_sheet
└── utils/
    ├── date_utils.dart          # تاریخ شمسی
    ├── expiry_utils.dart        # محاسبه اعتبار
    ├── user_avatar.dart         # آواتار کاربر (تصویر + حروف اول نام)
    ├── user_expiry.dart         # وضعیت اعتبار کاربر (کمکی برای لیست کاربران)
    └── shimmer_loading.dart     # افکت شیمر سبک (بدون پکیج خارجی)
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

# بازتولید فایل‌های DI و سریالایز (پس از هر تغییر در @Injectable / مدل‌ها)
rm -f lib/injection.config.dart && rm -rf .dart_tool/build
dart run build_runner build --delete-conflicting-outputs --force-jit

flutter run -d chrome
```

> پروژه از `dart:html` (انتخاب فایل) استفاده می‌کند، بنابراین هنگام بیلد با Wasm هشدار می‌گیرد (بی‌ضرر است). بیلد وب با `--no-wasm-dry-run` انجام می‌شود.

## 🧪 تست

```bash
flutter test test/user_model_page_type_test.dart test/expiry_utils_test.dart test/expired_account_guard_test.dart
```

| فایل | تعداد | موضوع |
| --- | --- | --- |
| `test/user_model_page_type_test.dart` | ۲ | `UserModel.toMap()` باید `page_type` را به‌صورت متن جدا شده با کاما برگرداند |
| `test/expiry_utils_test.dart` | ۱۰ | محاسبه اعتبار با `julianDayNumber` (تاریخ شمسی) |
| `test/expired_account_guard_test.dart` | ۷ | گیت مسدودسازی عملیات هنگام انقضای حساب |

> **نکته:** `test/widget_test.dart` قالب پیش‌فرض Flutter است و چون برنامه از `dart:html` استفاده می‌کند شکست می‌خورد — مرتبط با کارهای جدید نیست.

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
