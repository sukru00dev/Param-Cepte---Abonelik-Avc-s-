import 'package:flutter/material.dart';
import '../models/category.dart';

class PopularSubscription {
  final String name;
  final double defaultPrice;
  final SubscriptionCategory category;
  final IconData icon;
  final String cancellationUrl;

  const PopularSubscription({
    required this.name,
    required this.defaultPrice,
    required this.category,
    required this.icon,
    required this.cancellationUrl,
  });

  static const List<PopularSubscription> list = [
    PopularSubscription(
      name: 'Netflix',
      defaultPrice: 149.99,
      category: SubscriptionCategory.entertainment,
      icon: Icons.movie,
      cancellationUrl: 'https://www.netflix.com/cancelplan',
    ),
    PopularSubscription(
      name: 'Spotify',
      defaultPrice: 59.99,
      category: SubscriptionCategory.entertainment,
      icon: Icons.music_note,
      cancellationUrl: 'https://www.spotify.com/account/change-plan/',
    ),
    PopularSubscription(
      name: 'YouTube Premium',
      defaultPrice: 57.99,
      category: SubscriptionCategory.entertainment,
      icon: Icons.play_circle_filled,
      cancellationUrl: 'https://www.youtube.com/paid_memberships',
    ),
    PopularSubscription(
      name: 'Amazon Prime',
      defaultPrice: 39.00,
      category: SubscriptionCategory.subscriptions,
      icon: Icons.shopping_cart,
      cancellationUrl: 'https://www.amazon.com.tr/mc/pipeline/cancellation',
    ),
    PopularSubscription(
      name: 'Apple Music',
      defaultPrice: 19.99,
      category: SubscriptionCategory.entertainment,
      icon: Icons.music_note_outlined,
      cancellationUrl: 'https://support.apple.com/tr-tr/HT202039',
    ),
    PopularSubscription(
      name: 'Exxen',
      defaultPrice: 160.00,
      category: SubscriptionCategory.entertainment,
      icon: Icons.tv,
      cancellationUrl: 'https://www.exxen.com/tr/settings/subscription',
    ),
    PopularSubscription(
      name: 'Disney+',
      defaultPrice: 134.99,
      category: SubscriptionCategory.entertainment,
      icon: Icons.star,
      cancellationUrl: 'https://www.disneyplus.com/account/subscription',
    ),
    PopularSubscription(
      name: 'BluTV',
      defaultPrice: 99.90,
      category: SubscriptionCategory.entertainment,
      icon: Icons.tv_outlined,
      cancellationUrl: 'https://www.blutv.com/hesabim/abonelik-bilgilerim',
    ),
  ];
}
