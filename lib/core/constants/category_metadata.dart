import 'package:flutter/material.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class CategoryMeta {
  const CategoryMeta({
    required this.id,
    required this.icon,
    required this.color,
    required this.lightColor,
  });

  final String id;
  final IconData icon;
  final Color color;
  final Color lightColor;

  String displayName(AppLocalizations l10n) {
    switch (id) {
      case 'PROSPERITY':
        return l10n.categoryProsperity;
      case 'BUSINESS':
        return l10n.categoryBusiness;
      case 'IDENTITY':
        return l10n.categoryIdentity;
      case 'LEADERSHIP':
        return l10n.categoryLeadership;
      case 'SPIRITUAL':
        return l10n.categorySpiritual;
      case 'HEALTH':
        return l10n.categoryHealth;
      case 'MIRACLE':
        return l10n.categoryMiracle;
      default:
        return id;
    }
  }
}

abstract final class CategoryMetadata {
  static const Map<String, CategoryMeta> categories = {
    'PROSPERITY': CategoryMeta(
      id: 'PROSPERITY',
      icon: Icons.monetization_on_outlined,
      color: AppColors.primary,
      lightColor: Color(0xFFFFF8E1),
    ),
    'BUSINESS': CategoryMeta(
      id: 'BUSINESS',
      icon: Icons.business_center_outlined,
      color: Color(0xFF4FC3F7),
      lightColor: Color(0xFFE1F5FE),
    ),
    'IDENTITY': CategoryMeta(
      id: 'IDENTITY',
      icon: Icons.person_outline,
      color: Color(0xFFBA68C8),
      lightColor: Color(0xFFF3E5F5),
    ),
    'LEADERSHIP': CategoryMeta(
      id: 'LEADERSHIP',
      icon: Icons.groups_outlined,
      color: Color(0xFF81C784),
      lightColor: Color(0xFFE8F5E9),
    ),
    'SPIRITUAL': CategoryMeta(
      id: 'SPIRITUAL',
      icon: Icons.church_outlined,
      color: Color(0xFF90CAF9),
      lightColor: Color(0xFFE3F2FD),
    ),
    'HEALTH': CategoryMeta(
      id: 'HEALTH',
      icon: Icons.favorite_outline,
      color: Color(0xFFE57373),
      lightColor: Color(0xFFFFEBEE),
    ),
    'MIRACLE': CategoryMeta(
      id: 'MIRACLE',
      icon: Icons.auto_awesome,
      color: AppColors.primary,
      lightColor: Color(0xFFFFFDE7),
    ),
  };

  static CategoryMeta? forId(String id) => categories[id];

  static List<String> get allIds => categories.keys.toList();
}
