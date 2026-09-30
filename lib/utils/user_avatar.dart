import 'package:flutter/material.dart';

/// 👤 آواتارِ کاربر: اگر عکسِ پروفایل باشد آن را نشان می‌دهد، در غیر این
/// صورت حرفِ اولِ نام را به‌صورت دایره‌ای رنگی نمایش می‌دهد.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.radius = 24,
    this.isMe = false,
    this.showCameraHint = false,
  });

  /// آدرسِ عکسِ پروفایل (از ستون `logo_url`).
  final String imageUrl;

  /// نامِ کاربر (برای ساختن حرفِ اول و رنگِ پس‌زمینه).
  final String name;

  /// شعاعِ دایره.
  final double radius;

  /// آیا این آواتارِ خودِ ادمین است؟ (رنگِ ثابتِ برند می‌گیرد).
  final bool isMe;

  /// نمایشِ راهنمایِ «برای انتخاب کلیک کنید» (فقط حالتِ بدون عکس).
  final bool showCameraHint;

  // پالتِ رنگیِ ثابت برای آواتارهای بدون عکس.
  static const List<Color> _palette = [
    Color(0xFF3949AB),
    Color(0xFF00796B),
    Color(0xFFD81B60),
    Color(0xFF7B1FA2),
    Color(0xFF0288D1),
    Color(0xFFE64A19),
    Color(0xFF5E35B1),
    Color(0xFF00838F),
  ];

  Color _colorFor(String text) {
    if (isMe) return const Color(0xFF3949AB);
    var sum = 0;
    for (final codeUnit in text.codeUnits) {
      sum += codeUnit;
    }
    return _palette[sum % _palette.length];
  }

  String _initials(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+')).take(2).toList();
    return parts.map((p) => p[0]).join();
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(name);
    final hasImage = imageUrl.trim().isNotEmpty;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: hasImage ? Colors.white : color,
        border: Border.all(
          color: isMe ? color.withOpacity(0.4) : Colors.white,
          width: isMe ? 2.5 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: hasImage
            ? Image.network(
                imageUrl.trim(),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(color),
              )
            : _buildPlaceholder(color),
      ),
    );
  }

  Widget _buildPlaceholder(Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          _initials(name),
          style: TextStyle(
            fontSize: radius * 0.62,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        if (showCameraHint)
          Positioned(
            bottom: 2,
            child: Text(
              'برای انتخاب کلیک کنید',
              style: TextStyle(fontSize: radius * 0.22, color: Colors.white70),
            ),
          ),
      ],
    );
  }
}
