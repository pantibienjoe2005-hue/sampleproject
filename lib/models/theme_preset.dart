import 'package:flutter/material.dart';

class ThemePreset {
  final String id;
  final String name;
  final String description;
  final Color primary;
  final Color primaryContainer;
  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainerHighest;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color cardBackground;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color accentTape;

  const ThemePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.primary,
    required this.primaryContainer,
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainerHighest,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.cardBackground,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.accentTape,
  });
}

const List<ThemePreset> kThemePresets = [
  ThemePreset(
    id: 'terracotta_cozy',
    name: 'Tala Arawan Classic',
    description: 'Warm cream, burnt terracotta, and cozy scrapbook paper',
    primary: Color(0xFF882908),
    primaryContainer: Color(0xFFA8401F),
    surface: Color(0xFFFFF8F6),
    surfaceContainerLow: Color(0xFFFFF1EC),
    surfaceContainerHighest: Color(0xFFF8DDD3),
    secondaryContainer: Color(0xFFEEDCD4),
    onSecondaryContainer: Color(0xFF6D605A),
    cardBackground: Color(0xFFFBF6F1),
    onSurface: Color(0xFF261813),
    onSurfaceVariant: Color(0xFF57423C),
    outline: Color(0xFF8B716A),
    outlineVariant: Color(0xFFDEC0B8),
    accentTape: Color(0x99F8DDD3),
  ),
  ThemePreset(
    id: 'amber_autumn',
    name: 'Amber Autumn',
    description: 'Golden hour honey, roasted chestnut, and warm maple leaves',
    primary: Color(0xFFB45309),
    primaryContainer: Color(0xFFD97706),
    surface: Color(0xFFFFFBEB),
    surfaceContainerLow: Color(0xFFFEF7DA),
    surfaceContainerHighest: Color(0xFFFDE68A),
    secondaryContainer: Color(0xFFFDE8C7),
    onSecondaryContainer: Color(0xFF78350F),
    cardBackground: Color(0xFFFEF3C7),
    onSurface: Color(0xFF451A03),
    onSurfaceVariant: Color(0xFF78350F),
    outline: Color(0xFFB45309),
    outlineVariant: Color(0xFFF5D0A9),
    accentTape: Color(0x99FDE68A),
  ),
  ThemePreset(
    id: 'sage_sanctuary',
    name: 'Sage Sanctuary',
    description: 'Earthy botanical green, soft mist, and calming eucalyptus',
    primary: Color(0xFF2D5A3E),
    primaryContainer: Color(0xFF437A57),
    surface: Color(0xFFF4F7F4),
    surfaceContainerLow: Color(0xFFEAEFEA),
    surfaceContainerHighest: Color(0xFFD5E3D6),
    secondaryContainer: Color(0xFFDEE8DF),
    onSecondaryContainer: Color(0xFF2D5A3E),
    cardBackground: Color(0xFFE9EFE9),
    onSurface: Color(0xFF1B3524),
    onSurfaceVariant: Color(0xFF3B5E46),
    outline: Color(0xFF5C826A),
    outlineVariant: Color(0xFFC4D6C7),
    accentTape: Color(0x99D1E2D4),
  ),
  ThemePreset(
    id: 'lavender_dream',
    name: 'Lavender Dream',
    description: 'Soft pastel lilac, twilight dreams, and gentle floral notes',
    primary: Color(0xFF5B408A),
    primaryContainer: Color(0xFF7A58B5),
    surface: Color(0xFFF8F6FD),
    surfaceContainerLow: Color(0xFFF2EDFC),
    surfaceContainerHighest: Color(0xFFE6DCF8),
    secondaryContainer: Color(0xFFECE4F7),
    onSecondaryContainer: Color(0xFF4B3275),
    cardBackground: Color(0xFFF1ECFA),
    onSurface: Color(0xFF2A1C42),
    onSurfaceVariant: Color(0xFF564377),
    outline: Color(0xFF7B669F),
    outlineVariant: Color(0xFFD3C7E9),
    accentTape: Color(0x99E2D8F7),
  ),
];
