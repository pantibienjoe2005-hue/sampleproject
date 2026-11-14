import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/diary_state.dart';
import '../models/theme_preset.dart';
import '../theme/app_theme.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final activeTheme = diary.currentTheme;

    return Scaffold(
      backgroundColor: activeTheme.surface,
      appBar: AppBar(
        backgroundColor: activeTheme.surface,
        title: Text(
          "Themes Manager",
          style: GoogleFonts.literata(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: activeTheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // Header Description Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: activeTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: activeTheme.outlineVariant, width: 0.8),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeTheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.palette_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Cozy Aesthetics",
                          style: GoogleFonts.literata(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: activeTheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Tap any theme below to instantly apply it across your entire diary.",
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: activeTheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "TAP TO SWITCH THEME",
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: activeTheme.primaryContainer,
                  ),
                ),
                Text(
                  "Instant Apply",
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: activeTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Theme Cards List
            ...kThemePresets.map((preset) {
              final isCurrent = preset.id == activeTheme.id;
              return GestureDetector(
                onTap: () {
                  if (!isCurrent) {
                    diary.setTheme(preset);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: preset.cardBackground,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isCurrent
                          ? preset.primaryContainer
                          : preset.outlineVariant,
                      width: isCurrent ? 2.5 : 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: preset.primaryContainer.withValues(
                          alpha: isCurrent ? 0.18 : 0.04,
                        ),
                        blurRadius: isCurrent ? 16 : 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: preset.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    preset.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.literata(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: preset.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: isCurrent
                                ? Container(
                                    key: const ValueKey('active'),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: preset.primaryContainer,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          "Active",
                                          style: GoogleFonts.dmSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Container(
                                    key: const ValueKey('inactive'),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: preset.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: preset.outlineVariant,
                                        width: 0.6,
                                      ),
                                    ),
                                    child: Text(
                                      "Select",
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: preset.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        preset.description,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: preset.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Swatches & Tape Preview
                      Row(
                        children: [
                          _buildColorCircle(preset.primary, "Primary"),
                          const SizedBox(width: 8),
                          _buildColorCircle(
                              preset.primaryContainer, "Accent"),
                          const SizedBox(width: 8),
                          _buildColorCircle(
                              preset.surface, "Paper"),
                          const SizedBox(width: 8),
                          _buildColorCircle(
                              preset.accentTape, "Tape"),
                          const Spacer(),
                          ScrapbookTape(
                            width: 60,
                            height: 16,
                            angle: 0.02,
                            color: preset.accentTape,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildColorCircle(Color color, String label) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.12),
          width: 0.8,
        ),
      ),
    );
  }
}
