import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/avatar_url.dart';

/// Someone's round picture, or their initial (or [icon]) when they have none
/// or it does not load.
class PersonAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final double radius;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const PersonAvatar({
    super.key,
    required this.avatarUrl,
    required this.name,
    this.radius = 18,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final size = radius * 2;
    final fg = foregroundColor ?? c.textSecondary;
    final initial = name.trim().characters.firstOrNull?.toUpperCase();
    final fallback = Center(
      child: icon != null || initial == null
          ? Icon(icon ?? Icons.person_outline_rounded, size: radius * 1.1, color: fg)
          : Text(
              initial,
              style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w600, color: fg),
            ),
    );
    final image = avatarImage(avatarUrl);
    // The name always stands beside the picture.
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor ?? c.fill),
        child: image == null
            ? fallback
            : Image(
                image: image,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
