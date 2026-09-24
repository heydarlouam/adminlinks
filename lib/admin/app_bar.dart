
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';



class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool showMenuButton;              // 👈 اضافه شد
  final VoidCallback? onMenuPressed;      // 👈 اضافه شد
  final VoidCallback? onBackPressed;

  const CustomAppBar({
    super.key,
    required this.title,
    this.backgroundColor,
    this.foregroundColor,
    this.actions,
    this.showBackButton = true,
    this.showMenuButton = false,          // 👈 اضافه شد
    this.onMenuPressed,                   // 👈 اضافه شد
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    Widget? leading;

    if (showMenuButton) {
      leading = IconButton(
        icon: const Icon(Typicons.menu),
        onPressed: onMenuPressed,
        tooltip: 'منو',
      );
    } else if (showBackButton) {
      leading = IconButton(
        icon: const Icon(Typicons.left_open),
        onPressed: onBackPressed ?? () => Navigator.pop(context),
        tooltip: 'بازگشت',
      );
    }

    return AppBar(
      title: Text(
        title,
        style: TextStyle(color: foregroundColor ?? Colors.white),
      ),
      backgroundColor: backgroundColor ?? Colors.blue.shade700,
      foregroundColor: foregroundColor ?? Colors.white,
      actions: actions,
      leading: leading,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}


