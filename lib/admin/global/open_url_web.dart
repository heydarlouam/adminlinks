/// 🌐 پیاده‌سازیِ وب برای باز کردن لینک در مرورگر.
library;

import 'dart:html' as html;

/// باز کردن [url] در یک تب جدید مرورگر (Flutter Web).
void openUrlInNewTab(String url) {
  html.window.open(url, '_blank');
}
