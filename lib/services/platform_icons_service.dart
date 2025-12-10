import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Popüler platform bilgiler
class PlatformInfo {
  final String name;
  final IconData icon;
  final Color color;
  final String category;
  final String? assetPath; // Yeni alan: Asset dosya yolu

  const PlatformInfo({
    required this.name,
    required this.icon,
    required this.color,
    required this.category,
    this.assetPath,
  });
}

class PlatformIconsService {
  /// Kategorize edilmiş platformlar
  static final List<PlatformInfo> platforms = [
    // Eğlence - Streaming
    PlatformInfo(
      name: 'Netflix',
      icon: Icons.live_tv,
      color: Color(0xFFE50914),
      category: 'entertainment',
      assetPath: 'assets/images/platforms/netflix.png',
    ),
    PlatformInfo(
      name: 'Disney+',
      icon: FontAwesomeIcons.video,
      color: Color(0xFF113CCF),
      category: 'entertainment',
      assetPath: 'assets/images/platforms/disney.png',
    ),
    PlatformInfo(
      name: 'Amazon Prime',
      icon: FontAwesomeIcons.amazon,
      color: Color(0xFF00A8E1),
      category: 'entertainment',
      assetPath: 'assets/images/platforms/amazon_prime.png',
    ),
    PlatformInfo(
      name: 'HBO Max',
      icon: Icons.movie_filter,
      color: Color(0xFF7D3FD4),
      category: 'entertainment',
      // assetPath: 'assets/images/platforms/hbo.png', // İndirme başarısız olduysa kapalı kalsın veya generic ikon kullansın
    ),
    PlatformInfo(
      name: 'Apple TV+',
      icon: FontAwesomeIcons.apple,
      color: Color(0xFF000000),
      category: 'entertainment',
      // assetPath: 'assets/images/platforms/apple_tv.png',
    ),
    PlatformInfo(
      name: 'YouTube Premium',
      icon: FontAwesomeIcons.youtube,
      color: Color(0xFFFF0000),
      category: 'entertainment',
      assetPath: 'assets/images/platforms/youtube.png',
    ),

    // Eğlence - Müzik
    PlatformInfo(
      name: 'Spotify',
      icon: FontAwesomeIcons.spotify,
      color: Color(0xFF1DB954),
      category: 'entertainment',
      assetPath: 'assets/images/platforms/spotify.png',
    ),
    PlatformInfo(
      name: 'Apple Music',
      icon: FontAwesomeIcons.itunesNote,
      color: Color(0xFFFA243C),
      category: 'entertainment',
      assetPath: 'assets/images/platforms/apple_music.png',
    ),
    PlatformInfo(
      name: 'Deezer',
      icon: FontAwesomeIcons.deezer,
      color: Color(0xFFEF5466),
      category: 'entertainment',
    ),

    // Abonelikler - Bulut & Yazılım
    PlatformInfo(
      name: 'iCloud',
      icon: FontAwesomeIcons.cloud,
      color: Color(0xFF007AFF),
      category: 'subscriptions',
      // assetPath: 'assets/images/platforms/icloud.png',
    ),
    PlatformInfo(
      name: 'Google One',
      icon: FontAwesomeIcons.google,
      color: Color(0xFF4285F4),
      category: 'subscriptions',
      assetPath:
          'assets/images/platforms/google_drive.png', // Google One simgesi olarak Drive kullanıldı (benzer)
    ),
    PlatformInfo(
      name: 'Dropbox',
      icon: FontAwesomeIcons.dropbox,
      color: Color(0xFF0061FF),
      category: 'subscriptions',
      // assetPath: 'assets/images/platforms/dropbox.png',
    ),
    PlatformInfo(
      name: 'Adobe Creative Cloud',
      icon: FontAwesomeIcons.creativeCommons,
      color: Color(0xFFFF0000),
      category: 'subscriptions',
      assetPath: 'assets/images/platforms/adobe.png',
    ),
    PlatformInfo(
      name: 'Microsoft 365',
      icon: FontAwesomeIcons.microsoft,
      color: Color(0xFFD83B01),
      category: 'subscriptions',
      // assetPath: 'assets/images/platforms/microsoft.png',
    ),
    PlatformInfo(
      name: 'Slack',
      icon: FontAwesomeIcons.slack,
      color: Color(0xFF4A154B),
      category: 'subscriptions',
      assetPath: 'assets/images/platforms/slack.png',
    ),

    // Faturalar
    PlatformInfo(
      name: 'Elektrik',
      icon: FontAwesomeIcons.bolt,
      color: Color(0xFFFFB300),
      category: 'bills',
    ),
    PlatformInfo(
      name: 'Su',
      icon: FontAwesomeIcons.droplet,
      color: Color(0xFF2196F3),
      category: 'bills',
    ),
    PlatformInfo(
      name: 'Doğalgaz',
      icon: FontAwesomeIcons.fire,
      color: Color(0xFFFF5722),
      category: 'bills',
    ),
    PlatformInfo(
      name: 'İnternet',
      icon: FontAwesomeIcons.wifi,
      color: Color(0xFF00BCD4),
      category: 'bills',
    ),
    PlatformInfo(
      name: 'Telefon',
      icon: FontAwesomeIcons.mobileScreen,
      color: Color(0xFF9C27B0),
      category: 'bills',
    ),

    // Diğer
    PlatformInfo(
      name: 'Gym',
      icon: FontAwesomeIcons.dumbbell,
      color: Color(0xFF4CAF50),
      category: 'other',
    ),
    PlatformInfo(
      name: 'Kira',
      icon: FontAwesomeIcons.house,
      color: Color(0xFF795548),
      category: 'other',
    ),
    PlatformInfo(
      name: 'Sigorta',
      icon: FontAwesomeIcons.shieldHalved,
      color: Color(0xFF607D8B),
      category: 'other',
    ),
    PlatformInfo(
      name: 'Özel',
      icon: FontAwesomeIcons.star,
      color: Color(0xFF9E9E9E),
      category: 'other',
    ),
  ];

  /// Platform adına göre bilgi al
  static PlatformInfo? getPlatformByName(String name) {
    try {
      return platforms.firstWhere(
        (platform) => platform.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Kategoriye göre platformları getir
  static List<PlatformInfo> getPlatformsByCategory(String category) {
    return platforms.where((p) => p.category == category).toList();
  }

  /// Varsayılan platform bilgisi
  static PlatformInfo get defaultPlatform {
    return PlatformInfo(
      name: 'Diğer',
      icon: Icons.payment,
      color: Color(0xFF9E9E9E),
      category: 'other',
    );
  }
}
