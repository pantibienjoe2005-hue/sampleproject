import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/diary_state.dart';
import '../models/theme_preset.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final theme = diary.currentTheme;
    final totalEntries = diary.entries.length;
    final favoriteCount = diary.entries.where((e) => e.isFavorite).length;

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text(
          "Profile & Settings",
          style: GoogleFonts.literata(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: theme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // User Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardBackground,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: theme.outlineVariant, width: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: theme.onSurface.withValues(alpha: 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: theme.primaryContainer,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.primaryContainer.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          diary.displayName,
                          style: GoogleFonts.literata(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: theme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "@${diary.username} • ${diary.isAuthenticated ? 'Cloud Synced' : 'Local Mode'}",
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: theme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            diary.memberSince,
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Journaling Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    theme: theme,
                    title: "Total Memories",
                    value: "$totalEntries",
                    icon: Icons.auto_stories_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    theme: theme,
                    title: "Day Streak",
                    value: totalEntries > 0 ? "1 Day" : "0 Days",
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    theme: theme,
                    title: "Favorites",
                    value: "$favoriteCount",
                    icon: Icons.favorite_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Preferences Section
            Text(
              "PREFERENCES",
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: theme.primaryContainer,
              ),
            ),
            const SizedBox(height: 8),

            Material(
              color: theme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.outlineVariant, width: 0.8),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                        "Daily Reflection Reminder",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: theme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        "Gentle notification at 8:00 PM",
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                      value: diary.dailyReminder,
                      activeThumbColor: theme.primaryContainer,
                      onChanged: (val) {
                        diary.updatePreferences(dailyReminder: val);
                      },
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16, color: theme.outlineVariant.withValues(alpha: 0.5)),
                    SwitchListTile(
                      title: Text(
                        "App PIN Lock",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: theme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        "Require biometric / PIN to open diary",
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                      value: diary.pinLock,
                      activeThumbColor: theme.primaryContainer,
                      onChanged: (val) {
                        diary.updatePreferences(pinLock: val);
                      },
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16, color: theme.outlineVariant.withValues(alpha: 0.5)),
                    ListTile(
                      title: Text(
                        "Export Diary Memories",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: theme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        "Download your scrapbook entries as backup",
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Icon(Icons.download_rounded,
                          color: theme.primaryContainer),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Exporting ${diary.entries.length} memories to scrapbook package...",
                              style: GoogleFonts.dmSans(),
                            ),
                            backgroundColor: theme.primaryContainer,
                          ),
                        );
                      },
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16, color: theme.outlineVariant.withValues(alpha: 0.5)),
                    ListTile(
                      title: Text(
                        "Log Out",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: const Color(0xFFBA1A1A),
                        ),
                      ),
                      subtitle: Text(
                        "Return to log in screen",
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.logout_rounded,
                          color: Color(0xFFBA1A1A)),
                      onTap: () async {
                        await diary.signOut();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // About Section
            Center(
              child: Column(
                children: [
                  Text(
                    "TALA ARAWAN — Digital Scrapbook",
                    style: GoogleFonts.literata(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "UI designed with Google Stitch • Flutter 3.x",
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: theme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required ThemePreset theme,
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: theme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.outlineVariant, width: 0.8),
      ),
      child: Column(
        children: [
          Icon(icon, color: theme.primaryContainer, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.literata(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: theme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
