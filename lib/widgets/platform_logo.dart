import 'package:flutter/material.dart';
import '../services/platform_icons_service.dart';

class PlatformLogo extends StatelessWidget {
  final String platformName;
  final double size;
  final IconData? fallbackIcon;
  final Color? fallbackColor;

  const PlatformLogo({
    super.key,
    required this.platformName,
    this.size = 40,
    this.fallbackIcon,
    this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final platformInfo = PlatformIconsService.getPlatformByName(platformName);

    // 1. Asset Image Var mı?
    if (platformInfo?.assetPath != null) {
      return Image.asset(
        platformInfo!.assetPath!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Asset yüklenemezse fallback'e dön
          return _buildFallbackIcon();
        },
      );
    }

    // 2. Yoksa İkon Göster
    return _buildFallbackIcon(info: platformInfo);
  }

  Widget _buildFallbackIcon({PlatformInfo? info}) {
    final iconData = info?.icon ?? fallbackIcon ?? Icons.payment;
    final color = info?.color ?? fallbackColor ?? Colors.grey;

    return Icon(iconData, size: size, color: color);
  }
}
