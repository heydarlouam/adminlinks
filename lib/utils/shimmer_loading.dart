import 'package:flutter/material.dart';

/// افکت شیمر سبک و بدون نیاز به پکیج خارجی.
///
/// یک گرادیان روشن را روی [child] می‌کشد تا حالت «در حال دریافت اطلاعات»
/// را شبیه‌سازی کند. رنگ پس‌زمینه باید با رنگ زمینه‌ی فرزند هماهنگ باشد.
///
/// نکته: از `BlendMode.srcIn` استفاده می‌شود تا شیدر دقیقاً به شکل فرزند
/// (از جمله گوشه‌های گرد) قالب بخورد؛ در غیر این صورت لکه‌ی روشن به‌صورت یک
/// مستطیل تیز روی گوشه‌های گرد می‌افتد.
class ShimmerBox extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;

  const ShimmerBox({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFE8EAF6),
    this.highlightColor = Colors.white,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            // گرادیان از چپ به راست با لکه‌ی روشن متحرک
            final dx =
                _controller.value * (bounds.width * 1.6) - bounds.width * 0.3;
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(0),
            ).createShader(Rect.fromLTWH(dx, 0, bounds.width, bounds.height));
          },
          blendMode: BlendMode.srcIn,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// یک قالب مستطیلی با گوشه‌های گرد که معمولاً زیر [ShimmerBox] قرار می‌گیرد.
class ShimmerPlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Color color;

  const ShimmerPlaceholder({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.radius = 8,
    this.color = const Color(0xFFE8EAF6),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
