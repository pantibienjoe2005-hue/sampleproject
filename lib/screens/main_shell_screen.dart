import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/diary_state.dart';
import '../models/theme_preset.dart';
import 'home_calendar_screen.dart';
import 'library_screen.dart';
import 'themes_screen.dart';
import 'profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final theme = diary.currentTheme;

    final List<Widget> screens = [
      HomeCalendarScreen(onTabChange: _onTabTapped),
      const LibraryScreen(),
      const ThemesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.surface,
          border: Border(
            top: BorderSide(
              color: theme.outlineVariant.withValues(alpha: 0.6),
              width: 0.8,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.onSurface.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _buildNavItem(
                    theme: theme,
                    index: 0,
                    icon: Icons.calendar_month_outlined,
                    activeIcon: Icons.calendar_month_rounded,
                    label: "Calendar",
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    theme: theme,
                    index: 1,
                    icon: Icons.auto_stories_outlined,
                    activeIcon: Icons.auto_stories_rounded,
                    label: "Library",
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    theme: theme,
                    index: 2,
                    icon: Icons.palette_outlined,
                    activeIcon: Icons.palette_rounded,
                    label: "Themes",
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    theme: theme,
                    index: 3,
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: "Profile",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required ThemePreset theme,
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => _onTabTapped(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.primaryContainer.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 22,
              color: isSelected
                  ? theme.primaryContainer
                  : theme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? theme.primaryContainer
                    : theme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
