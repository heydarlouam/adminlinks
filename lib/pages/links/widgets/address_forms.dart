import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class CreateAddressForm extends StatefulWidget {
  final Map<String, dynamic> category;
  final int existingCount;
  final Future<void> Function({
    required String nameFa,
    required String linkUrl,
    required String iconUrl,
  })
  onSave;

  const CreateAddressForm({
    super.key,
    required this.category,
    required this.existingCount,
    required this.onSave,
  });

  @override
  State<CreateAddressForm> createState() => _CreateAddressFormState();
}

class _CreateAddressFormState extends State<CreateAddressForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _linkController;
  LatLng? _pickedLocation;
  String _provider = 'google';
  bool _isSaving = false;
  bool _isUpdatingFromListener = false;

  @override
  void initState() {
    super.initState();
    final baseName = widget.category['name_fa'] ?? 'آدرس';
    _nameController = TextEditingController(
      text: widget.existingCount > 0
          ? '$baseName ${widget.existingCount + 1}'
          : baseName,
    );
    _linkController = TextEditingController();

    // ✅ مهم: تشخیص provider از روی category
    _provider = _detectProviderFromCategory(widget.category);
    print('🎯 CreateAddressForm: Detected provider from category = $_provider');

    _linkController.addListener(_detectProviderFromLink);
  }

  /// ✅ تشخیص provider از روی category (name_fa یا icon_url یا type)
  String _detectProviderFromCategory(Map<String, dynamic> category) {
    final nameFa = (category['name_fa'] ?? '').toString().toLowerCase();
    final iconUrl = (category['icon_url'] ?? '').toString().toLowerCase();
    final subtype = (category['subtype'] ?? '').toString().toLowerCase();

    // چک کردن نام فارسی
    if (nameFa.contains('نشان') ||
        nameFa.contains('neshan') ||
        iconUrl.contains('neshan') ||
        subtype.contains('neshan')) {
      return 'neshan';
    }
    if (nameFa.contains('بلد') ||
        nameFa.contains('balad') ||
        iconUrl.contains('balad') ||
        subtype.contains('balad')) {
      return 'balad';
    }
    if (nameFa.contains('ویز') ||
        nameFa.contains('waze') ||
        iconUrl.contains('waze') ||
        subtype.contains('waze')) {
      return 'waze';
    }
    if (nameFa.contains('گوگل') ||
        nameFa.contains('google') ||
        iconUrl.contains('google') ||
        subtype.contains('google')) {
      return 'google';
    }

    // پیش‌فرض
    return 'google';
  }

  void _detectProviderFromLink() {
    if (_isUpdatingFromListener) return;

    final link = _linkController.text.trim();
    if (link.isEmpty) {
      if (mounted && _pickedLocation != null) {
        setState(() => _pickedLocation = null);
      }
      return;
    }

    final info = MapUtils.parseUrl(link);
    if (info != null) {
      final newProvider = info.provider;
      final newLocation = LatLng(info.lat, info.lng);

      final providerChanged = newProvider != _provider;
      final locationChanged =
          _pickedLocation == null ||
          _pickedLocation!.latitude != newLocation.latitude ||
          _pickedLocation!.longitude != newLocation.longitude;

      if (providerChanged || locationChanged) {
        _isUpdatingFromListener = true;
        setState(() {
          _provider = newProvider;
          _pickedLocation = newLocation;
        });
        _isUpdatingFromListener = false;
      }
    }
  }

  @override
  void dispose() {
    _linkController.removeListener(_detectProviderFromLink);
    _nameController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  /// ✅ انتخاب از روی نقشه
  Future<void> _pickLocationOnMap() async {
    print('🗺️ Opening map with provider: $_provider');

    final result = await Navigator.push<MapResult>(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(
          initialLatitude: _pickedLocation?.latitude,
          initialLongitude: _pickedLocation?.longitude,
          addressTitle: _nameController.text,
          initialProvider: _provider, // ✅ provider از category
        ),
      ),
    );

    if (result != null) {
      // ✅ URL بر اساس provider ساخته میشه (که همون provider category هست)
      final newUrl = MapUtils.buildMapUrl(
        lat: result.point.latitude,
        lng: result.point.longitude,
        provider:
            _provider, // ✅ مهم: از _provider استفاده کن نه result.provider
      );

      print('🔗 Generated URL for $_provider: $newUrl');

      _isUpdatingFromListener = true;
      setState(() {
        _pickedLocation = result.point;
        _linkController.text = newUrl;
      });
      _isUpdatingFromListener = false;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final link = _linkController.text.trim();

    if (name.isEmpty) {
      _showError('لطفاً نام آدرس را وارد کنید');
      return;
    }
    if (link.isEmpty) {
      _showError('لطفاً از روی نقشه مکان را انتخاب کنید');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        nameFa: name,
        linkUrl: link,
        iconUrl: widget.category['icon_url'] ?? '',
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    final providerLabel = MapUtils.getProviderLabel(_provider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // ✅ نمایش پلتفرم
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.teal.shade200),
          ),
          child: Row(
            children: [
              const Icon(Typicons.link, size: 18, color: Colors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'پلتفرم: $providerLabel',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'تعداد: ${widget.existingCount}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.teal.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'نام آدرس',
            prefixIcon: Icon(Typicons.pencil, color: Colors.teal),
            border: OutlineInputBorder(),
            hintText: 'مثال: دفتر مرکزی',
          ),
        ),
        const SizedBox(height: 12),

        // ✅ دکمه انتخاب از روی نقشه
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _pickLocationOnMap,
            icon: const Icon(Icons.map, color: Colors.teal),
            label: Text(
              _pickedLocation == null
                  ? '📍 انتخاب مکان از روی نقشه'
                  : '✅ مکان انتخاب شد (ویرایش)',
              style: const TextStyle(fontSize: 14),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.teal,
              side: BorderSide(
                color: _pickedLocation == null ? Colors.teal : Colors.green,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // ✅ نمایش موقعیت انتخاب‌شده
        if (_pickedLocation != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_pickedLocation!.latitude.toStringAsFixed(6)}, '
                    '${_pickedLocation!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),

        // ✅ فیلد لینک (readonly - چون خودکار ساخته میشه)
        TextField(
          controller: _linkController,
          maxLines: 2,
          readOnly: true,
          enabled: false,
          decoration: InputDecoration(
            labelText: 'آدرس لینک ($providerLabel)',
            prefixIcon: const Icon(Typicons.link, color: Colors.teal),
            border: const OutlineInputBorder(),
            hintText: 'بعد از انتخاب از روی نقشه پر می‌شود',
            filled: true,
            fillColor: Colors.grey.shade100,
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('ایجاد آدرس', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class MapUtils {
  /// ✅ تشخیص پلتفرم از روی URL با اولویت‌بندی دقیق
  static MapLocationInfo? parseUrl(String url) {
    if (url.isEmpty) return null;

    final trimmedUrl = url.trim().toLowerCase();
    final originalUrl = url.trim();

    // ============================================================
    // 1️⃣ Waze - چک اول (چون ممکنه شامل google هم باشه)
    // ============================================================
    if (trimmedUrl.contains('waze.com') ||
        trimmedUrl.contains('waze.ir') ||
        trimmedUrl.contains('waze://')) {
      print('🔍 Detected: Waze platform');

      // ll=lat%2Clng یا ll=lat,lng
      final llMatch = RegExp(
        r'll=([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (llMatch != null) {
        return MapLocationInfo(
          lat: double.parse(llMatch.group(1)!),
          lng: double.parse(llMatch.group(2)!),
          provider: 'waze',
        );
      }

      // to=ll.lat%2Clng
      final toMatch = RegExp(
        r'to=ll\.([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (toMatch != null) {
        return MapLocationInfo(
          lat: double.parse(toMatch.group(1)!),
          lng: double.parse(toMatch.group(2)!),
          provider: 'waze',
        );
      }

      // q=lat,lng
      final qMatch = RegExp(
        r'q=([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (qMatch != null) {
        return MapLocationInfo(
          lat: double.parse(qMatch.group(1)!),
          lng: double.parse(qMatch.group(2)!),
          provider: 'waze',
        );
      }
    }

    // ============================================================
    // 2️⃣ Balad (بلد) - چک دوم
    // ============================================================
    if (trimmedUrl.contains('balad.ir') || trimmedUrl.contains('balad.app')) {
      print('🔍 Detected: Balad platform');

      // ✅ فرمت جدید مسیریابی: directions/driving?destination=lng,lat
      final directionsMatch = RegExp(
        r'directions/driving\?destination=([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (directionsMatch != null) {
        return MapLocationInfo(
          lat: double.parse(directionsMatch.group(2)!), // دومی lat
          lng: double.parse(directionsMatch.group(1)!), // اولی lng
          provider: 'balad',
        );
      }

      // #zoom/lat/lng (فرمت قدیمی)
      final hashMatch = RegExp(
        r'#\d+(?:\.\d+)?/([\d.-]+)/([\d.-]+)',
      ).firstMatch(trimmedUrl);
      if (hashMatch != null) {
        return MapLocationInfo(
          lat: double.parse(hashMatch.group(1)!),
          lng: double.parse(hashMatch.group(2)!),
          provider: 'balad',
        );
      }

      // query=lat,lng یا query=lat%2Clng (فرمت قدیمی)
      final queryMatch = RegExp(
        r'query=([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (queryMatch != null) {
        return MapLocationInfo(
          lat: double.parse(queryMatch.group(1)!),
          lng: double.parse(queryMatch.group(2)!),
          provider: 'balad',
        );
      }

      // latitude=lat&longitude=lng (فرمت قدیمی)
      final latMatch = RegExp(
        r'latitude=([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      final lngMatch = RegExp(
        r'longitude=([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (latMatch != null && lngMatch != null) {
        return MapLocationInfo(
          lat: double.parse(latMatch.group(1)!),
          lng: double.parse(lngMatch.group(1)!),
          provider: 'balad',
        );
      }

      // /location/lat,lng (فرمت قدیمی)
      final pathMatch = RegExp(
        r'/location/([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (pathMatch != null) {
        return MapLocationInfo(
          lat: double.parse(pathMatch.group(1)!),
          lng: double.parse(pathMatch.group(2)!),
          provider: 'balad',
        );
      }
    } // ============================================================
    // 2️⃣ Balad (بلد) - چک دوم
    // ============================================================
    if (trimmedUrl.contains('balad.ir') || trimmedUrl.contains('balad.app')) {
      print('🔍 Detected: Balad platform');

      // ✅ فرمت جدید مسیریابی: directions/driving?destination=lng,lat
      final directionsMatch = RegExp(
        r'directions/driving\?destination=([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (directionsMatch != null) {
        return MapLocationInfo(
          lat: double.parse(directionsMatch.group(2)!), // دومی lat
          lng: double.parse(directionsMatch.group(1)!), // اولی lng
          provider: 'balad',
        );
      }

      // #zoom/lat/lng (فرمت قدیمی)
      final hashMatch = RegExp(
        r'#\d+(?:\.\d+)?/([\d.-]+)/([\d.-]+)',
      ).firstMatch(trimmedUrl);
      if (hashMatch != null) {
        return MapLocationInfo(
          lat: double.parse(hashMatch.group(1)!),
          lng: double.parse(hashMatch.group(2)!),
          provider: 'balad',
        );
      }

      // query=lat,lng یا query=lat%2Clng (فرمت قدیمی)
      final queryMatch = RegExp(
        r'query=([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (queryMatch != null) {
        return MapLocationInfo(
          lat: double.parse(queryMatch.group(1)!),
          lng: double.parse(queryMatch.group(2)!),
          provider: 'balad',
        );
      }

      // latitude=lat&longitude=lng (فرمت قدیمی)
      final latMatch = RegExp(
        r'latitude=([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      final lngMatch = RegExp(
        r'longitude=([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (latMatch != null && lngMatch != null) {
        return MapLocationInfo(
          lat: double.parse(latMatch.group(1)!),
          lng: double.parse(lngMatch.group(1)!),
          provider: 'balad',
        );
      }

      // /location/lat,lng (فرمت قدیمی)
      final pathMatch = RegExp(
        r'/location/([\d.-]+)(?:%2c|,)([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (pathMatch != null) {
        return MapLocationInfo(
          lat: double.parse(pathMatch.group(1)!),
          lng: double.parse(pathMatch.group(2)!),
          provider: 'balad',
        );
      }
    }

    if (trimmedUrl.contains('neshan.org') || trimmedUrl.contains('nshn.ir')) {
      // ✅ فرمت رسمی جدید (اولویت اول)
      final queryMatch = RegExp(
        r'[?&]lat=([\d.-]+)[^&]*&lng=([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (queryMatch != null) {
        return MapLocationInfo(
          lat: double.parse(queryMatch.group(1)!),
          lng: double.parse(queryMatch.group(2)!),
          provider: 'neshan',
        );
      }
      // فرمت‌های قدیمی برای سازگاری با لینک‌های قبلی که کاربرا قبلاً ذخیره کردن...
      final atMatch = RegExp(
        r'@([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);

      if (atMatch != null) {
        return MapLocationInfo(
          lat: double.parse(atMatch.group(1)!),
          lng: double.parse(atMatch.group(2)!),
          provider: 'neshan',
        );
      }
      // /maps/lat,lng
      final mapsMatch = RegExp(
        r'/maps/([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (mapsMatch != null) {
        return MapLocationInfo(
          lat: double.parse(mapsMatch.group(1)!),
          lng: double.parse(mapsMatch.group(2)!),
          provider: 'neshan',
        );
      }
    }

    // ============================================================
    // 4️⃣ Google Maps - چک چهارم
    // ============================================================
    if (trimmedUrl.contains('google.com/maps') ||
        trimmedUrl.contains('maps.google.com') ||
        trimmedUrl.contains('goo.gl/maps') ||
        trimmedUrl.contains('google.ir/maps')) {
      print('🔍 Detected: Google platform');

      // q=lat,lng
      final qMatch = RegExp(
        r'[?&]q=([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (qMatch != null) {
        return MapLocationInfo(
          lat: double.parse(qMatch.group(1)!),
          lng: double.parse(qMatch.group(2)!),
          provider: 'google',
        );
      }

      // @lat,lng
      final atMatch = RegExp(
        r'@([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (atMatch != null) {
        return MapLocationInfo(
          lat: double.parse(atMatch.group(1)!),
          lng: double.parse(atMatch.group(2)!),
          provider: 'google',
        );
      }

      // ll=lat,lng
      final llMatch = RegExp(
        r'[?&]ll=([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (llMatch != null) {
        return MapLocationInfo(
          lat: double.parse(llMatch.group(1)!),
          lng: double.parse(llMatch.group(2)!),
          provider: 'google',
        );
      }

      // center=lat,lng
      final centerMatch = RegExp(
        r'[?&]center=([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (centerMatch != null) {
        return MapLocationInfo(
          lat: double.parse(centerMatch.group(1)!),
          lng: double.parse(centerMatch.group(2)!),
          provider: 'google',
        );
      }

      // daddr=lat,lng (برای مسیریابی)
      final daddrMatch = RegExp(
        r'[?&]daddr=([\d.-]+),([\d.-]+)',
        caseSensitive: false,
      ).firstMatch(trimmedUrl);
      if (daddrMatch != null) {
        return MapLocationInfo(
          lat: double.parse(daddrMatch.group(1)!),
          lng: double.parse(daddrMatch.group(2)!),
          provider: 'google',
        );
      }
    }

    // ============================================================
    // 5️⃣ تشخیص عمومی - اگه فقط lat,lng در URL بود
    // ============================================================
    final genericMatch = RegExp(
      r'([\d]{1,3}\.[\d]{4,})[,/]([\d]{1,3}\.[\d]{4,})',
    ).firstMatch(originalUrl);
    if (genericMatch != null) {
      final lat = double.tryParse(genericMatch.group(1)!);
      final lng = double.tryParse(genericMatch.group(2)!);
      if (lat != null && lng != null && _isValidCoordinate(lat, lng)) {
        print('🔍 Detected: Generic coordinate (defaulting to Google)');
        return MapLocationInfo(lat: lat, lng: lng, provider: 'google');
      }
    }

    print('❌ Could not parse URL: $originalUrl');
    return null;
  }

  static bool _isValidCoordinate(double lat, double lng) {
    return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
  }

  /// ✅ ساخت URL بر اساس پلتفرم
  static String buildMapUrl({
    required double lat,
    required double lng,
    String provider = 'google',
  }) {
    // ✅ چک نهایی برای اطمینان از provider معتبر
    final validProvider =
        ['google', 'balad', 'neshan', 'waze'].contains(provider)
        ? provider
        : 'google';

    print('🔗 Building URL for provider: $validProvider');

    switch (validProvider) {
      case 'balad':
        return 'https://balad.ir/directions/driving?destination=$lng,$lat';

      case 'neshan':
        return 'https://nshn.ir/?lat=$lat&lng=$lng';
      case 'waze':
        return 'https://waze.com/ul?ll=$lat%2C$lng&navigate=yes';

      case 'google':
      default:
        return 'https://www.google.com/maps?q=$lat,$lng';
    }
  }

  static String getProviderLabel(String provider) {
    switch (provider) {
      case 'google':
        return 'Google Maps';
      case 'balad':
        return 'بلد';
      case 'neshan':
        return 'نشان';
      case 'waze':
        return 'Waze';
      default:
        return 'Google Maps';
    }
  }
}

class MapResult {
  final LatLng point;
  final String provider;

  MapResult({required this.point, required this.provider});
}

class MapPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? addressTitle;
  final String? initialProvider;

  const MapPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.addressTitle,
    this.initialProvider,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  late String _selectedProvider;
  late final MapController _mapController;
  late LatLng _selectedPoint;
  late LatLng _mapCenter;
  bool _isMoving = false;

  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _showResults = false;

  double _currentZoom = 15;

  final String apiKey =
      'eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIsImp0aSI6ImMzNjVkMDg2NjdmMzgxZDY1ZmI2NzU0ODcwNDJmZTQ1M2I1MzgxODEyMWY5YTE2OTIwNjFlNDY2NDA2MmNlYzE0NjZmNzIzZDEzMzk4NTk1In0.eyJhdWQiOiIyODIxMyIsImp0aSI6ImMzNjVkMDg2NjdmMzgxZDY1ZmI2NzU0ODcwNDJmZTQ1M2I1MzgxODEyMWY5YTE2OTIwNjFlNDY2NDA2MmNlYzE0NjZmNzIzZDEzMzk4NTk1IiwiaWF0IjoxNzIxOTQwODg3LCJuYmYiOjE3MjE5NDA4ODcsImV4cCI6MTcyNDUzMjg4Nywic3ViIjoiIiwic2NvcGVzIjpbImJhc2ljIl19.P-HVICCEemigM5vv_lYuxVogPRp3_Tpa1-6zJWONRJ9BfsWXKd4B6FPgnxmJg1wkSGOXc_GFFoeZuFrf9nRfJzwdofkbFbI9yrtWWMATW2PIY8zjd_2SoZ4O94HE-AfyPOO4Dq_V7TJV1xiGinIJdyFCCfMBAuxN-2p8etP5UF2R6r9gDqxXpeVXiHbDx2zB9nTpONG_rlCi26SJ4Y63rDhsAOppdW6v0bP8bF7wkcOJ_z2lwzaWpcOnvJ0uP0cnYc_y9MiINw_P0g79MWMV-ntFNaaj_LU5G_kvSb9y0uWbmFrPgLoEgRFkdkRK2OEAORd9b5ux_iJGnkYV39UHPQ';

  @override
  void initState() {
    super.initState();
    _selectedProvider = widget.initialProvider ?? 'google';
    print('🗺️ MapPickerScreen: provider = $_selectedProvider');

    _mapController = MapController();
    final initialLat = widget.initialLatitude ?? 35.6892;
    final initialLng = widget.initialLongitude ?? 51.3890;
    _selectedPoint = LatLng(initialLat, initialLng);
    _mapCenter = _selectedPoint;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isSearching = true;
      _showResults = true;
    });

    try {
      final url = Uri.parse('https://map.ir/search/v2/autocomplete');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'x-api-key': apiKey},
        body: jsonEncode({'text': query}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map && data.containsKey('value')) {
          setState(() {
            _searchResults.clear();
            _searchResults.addAll(
              (data['value'] as List)
                  .map(
                    (item) => {
                      'title': item['title']?.toString() ?? '',
                      'address': item['address']?.toString() ?? '',
                      'lat': (item['geom']?['coordinates']?[1] ?? 0).toDouble(),
                      'lng': (item['geom']?['coordinates']?[0] ?? 0).toDouble(),
                    },
                  )
                  .toList(),
            );
          });
        }
      }
    } catch (e) {
      print('❌ Search error: $e');
    }

    setState(() => _isSearching = false);
  }

  void _moveToResult(Map<String, dynamic> result) {
    final point = LatLng(result['lat'], result['lng']);
    setState(() {
      _selectedPoint = point;
      _mapCenter = point;
      _showResults = false;
      _searchController.text = result['title'];
    });
    _mapController.move(point, _currentZoom);
    FocusScope.of(context).unfocus();
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchResults.clear();
      _showResults = false;
    });
  }

  void _zoomIn() {
    if (_currentZoom < 18) {
      _currentZoom += 1;
      _mapController.move(_mapCenter, _currentZoom);
      setState(() {});
    }
  }

  void _zoomOut() {
    if (_currentZoom > 9) {
      _currentZoom -= 1;
      _mapController.move(_mapCenter, _currentZoom);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final providerLabel = MapUtils.getProviderLabel(_selectedProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.addressTitle ?? 'انتخاب موقعیت روی نقشه'),
        backgroundColor: isDark ? Colors.grey[900] : Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Typicons.location),
            tooltip: 'موقعیت من',
            onPressed: () {
              _mapController.move(_selectedPoint, 15);
              setState(() => _currentZoom = 15);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPoint,
              initialZoom: _currentZoom,
              minZoom: 9,
              maxZoom: 18,
              onPositionChanged: (camera, hasGesture) {
                setState(() {
                  _mapCenter = camera.center;
                  _isMoving = true;
                });
              },
              onMapReady: () {
                setState(() {
                  _currentZoom = _mapController.camera.zoom;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://map.ir/shiveh/xyz/1_2.0.0/Shiveh:Shiveh@EPSG:3857@png/{z}/{x}/{y}.png'
                    '?x-api-key=$apiKey',
              ),
            ],
          ),

          // 🔍 نوار جستجو
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    textAlign: TextAlign.right,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _searchLocation,
                    decoration: InputDecoration(
                      hintText: 'جستجوی مکان...',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                      prefixIcon: _isSearching
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(
                                Typicons.search,
                                color: Colors.blue,
                              ),
                              onPressed: () =>
                                  _searchLocation(_searchController.text),
                            ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Typicons.cancel_outline,
                                color: Colors.grey,
                              ),
                              onPressed: _clearSearch,
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (_showResults && _searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 250),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _searchResults.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _searchResults[index];
                        return ListTile(
                          dense: true,
                          leading: const Icon(
                            Typicons.location,
                            color: Colors.blue,
                          ),
                          title: Text(
                            item['title'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.right,
                          ),
                          subtitle: Text(
                            item['address'] ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => _moveToResult(item),
                        );
                      },
                    ),
                  ),
                if (_showResults &&
                    _searchResults.isEmpty &&
                    !_isSearching &&
                    _searchController.text.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Typicons.cancel_outline, color: Colors.grey),
                        SizedBox(width: 8),
                        Text(
                          'نتیجه‌ای یافت نشد',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // 📍 پین وسط
          IgnorePointer(
            child: Center(
              child: AnimatedSlide(
                offset: _isMoving ? const Offset(0, -0.1) : Offset.zero,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Typicons.location,
                  color: Colors.red,
                  size: 60,
                ),
              ),
            ),
          ),

          // 🔍 دکمه‌های زوم
          Positioned(
            right: 12,
            top: 200,
            child: Column(
              children: [
                _buildZoomButton(
                  icon: Typicons.plus_outline,
                  onPressed: _zoomIn,
                  enabled: _currentZoom < 18,
                ),
                const SizedBox(height: 8),
                _buildZoomButton(
                  icon: Typicons.minus_outline,
                  onPressed: _zoomOut,
                  enabled: _currentZoom > 9,
                ),
              ],
            ),
          ),

          // 📌 کارت پایین
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Typicons.location,
                        color: Colors.blue.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'موقعیت انتخاب‌شده',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      // 🏷️ نمایش provider (فقط نمایشی - بدون انتخاب)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Typicons.link,
                              size: 14,
                              color: Colors.blue.shade700,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              providerLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Latitude (عرض)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _mapCenter.latitude.toStringAsFixed(6),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Longitude (طول)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _mapCenter.longitude.toStringAsFixed(6),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        print('✅ Confirming with provider: $_selectedProvider');
                        Navigator.of(context).pop<MapResult>(
                          MapResult(
                            point: _mapCenter,
                            provider: _selectedProvider,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle),
                      label: Text(
                        'تایید با $providerLabel',
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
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
        ],
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool enabled,
  }) {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(10),
      color: enabled ? Colors.white : Colors.grey.shade200,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: enabled ? Colors.blue.shade700 : Colors.grey.shade400,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class EditAddressForm extends StatefulWidget {
  final Map<String, dynamic> address;
  final Future<void> Function({
    required String nameFa,
    required String linkUrl,
    required String iconUrl,
  })
  onSave;
  final Future<void> Function() onDelete;

  const EditAddressForm({
    super.key,
    required this.address,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditAddressForm> createState() => _EditAddressFormState();
}

class _EditAddressFormState extends State<EditAddressForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _linkController;
  LatLng? _pickedLocation;
  String _provider = 'google';
  bool _isSaving = false;

  // ✅ برای جلوگیری از loop بی‌نهایت در listener
  bool _isUpdatingFromListener = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.address['name_fa'] ?? '',
    );
    _linkController = TextEditingController(
      text: widget.address['link_url'] ?? '',
    );

    // ✅ تشخیص provider از URL موجود در initState
    _detectProviderFromUrl(widget.address['link_url'] ?? '');

    // ✅ گوش دادن به تغییرات لینک
    _linkController.addListener(_detectProviderFromLink);
  }

  /// ✅ تشخیص provider و مختصات از URL (برای initState)
  void _detectProviderFromUrl(String url) {
    if (url.isEmpty) return;
    final info = MapUtils.parseUrl(url);
    if (info != null) {
      _pickedLocation = LatLng(info.lat, info.lng);
      _provider = info.provider;
    }
  }

  /// ✅ وقتی کاربر لینک رو تغییر داد، provider و مختصات رو دوباره تشخیص بده
  void _detectProviderFromLink() {
    if (_isUpdatingFromListener) return;

    final link = _linkController.text.trim();
    if (link.isEmpty) {
      if (mounted && _pickedLocation != null) {
        setState(() {
          _pickedLocation = null;
        });
      }
      return;
    }

    final info = MapUtils.parseUrl(link);
    if (info != null) {
      final newProvider = info.provider;
      final newLocation = LatLng(info.lat, info.lng);

      final providerChanged = newProvider != _provider;
      final locationChanged =
          _pickedLocation == null ||
          _pickedLocation!.latitude != newLocation.latitude ||
          _pickedLocation!.longitude != newLocation.longitude;

      if (providerChanged || locationChanged) {
        _isUpdatingFromListener = true;
        setState(() {
          _provider = newProvider;
          _pickedLocation = newLocation;
        });
        _isUpdatingFromListener = false;
      }
    }
  }

  @override
  void dispose() {
    _linkController.removeListener(_detectProviderFromLink);
    _nameController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  /// ✅ انتخاب مکان از روی نقشه
  Future<void> _pickLocationOnMap() async {
    // اگه لینک فعلی معتبره، ازش مختصات رو بگیر
    LatLng? initial;
    if (_linkController.text.isNotEmpty) {
      final info = MapUtils.parseUrl(_linkController.text.trim());
      if (info != null) {
        initial = LatLng(info.lat, info.lng);
        _provider = info.provider;
      }
    }

    final result = await Navigator.push<MapResult>(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(
          initialLatitude: initial?.latitude ?? _pickedLocation?.latitude,
          initialLongitude: initial?.longitude ?? _pickedLocation?.longitude,
          addressTitle: _nameController.text,
          initialProvider: _provider,
        ),
      ),
    );

    if (result != null) {
      _isUpdatingFromListener = true;
      setState(() {
        _pickedLocation = result.point;
        _provider = result.provider;
        _linkController.text = MapUtils.buildMapUrl(
          lat: result.point.latitude,
          lng: result.point.longitude,
          provider: result.provider,
        );
      });
      _isUpdatingFromListener = false;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final link = _linkController.text.trim();

    if (name.isEmpty) {
      _showError('لطفاً نام آدرس را وارد کنید');
      return;
    }
    if (link.isEmpty) {
      _showError('لطفاً آدرس لینک را وارد کنید');
      return;
    }
    if (MapUtils.parseUrl(link) == null) {
      _showError(
        'آدرس وارد شده معتبر نیست. لطفاً از روی نقشه انتخاب کنید یا لینک معتبر وارد کنید',
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        nameFa: name,
        linkUrl: link,
        iconUrl: widget.address['icon_url'] ?? '',
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // ✅ فیلد نام آدرس
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'نام آدرس',
            prefixIcon: Icon(Typicons.pencil, color: Colors.teal),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        // ✅ دکمه تغییر مکان روی نقشه
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _pickLocationOnMap,
            icon: const Icon(Icons.map, color: Colors.teal),
            label: const Text(
              '🗺️ تغییر مکان روی نقشه',
              style: TextStyle(fontSize: 14),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.teal,
              side: const BorderSide(color: Colors.teal, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // ✅ نمایش کارت اطلاعات مکان
        if (_pickedLocation != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.teal, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_pickedLocation!.latitude.toStringAsFixed(6)}, '
                    '${_pickedLocation!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // 🏷️ نمایش provider
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    MapUtils.getProviderLabel(_provider),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),

        // ✅ فیلد لینک
        TextField(
          controller: _linkController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'آدرس لینک',
            prefixIcon: Icon(Typicons.link, color: Colors.teal),
            border: OutlineInputBorder(),
            hintText: 'https://www.google.com/maps?q=35.6892,51.3890',
          ),
          keyboardType: TextInputType.url,
        ),

        // ✅ نمایش راهنما
        if (_linkController.text.isNotEmpty && _pickedLocation != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '✅ لینک ${MapUtils.getProviderLabel(_provider)} شناسایی شد',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        // ✅ دکمه‌های ذخیره و حذف
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await widget.onDelete();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class MapLocationInfo {
  final double lat;
  final double lng;
  final String provider;

  MapLocationInfo({
    required this.lat,
    required this.lng,
    required this.provider,
  });
}
