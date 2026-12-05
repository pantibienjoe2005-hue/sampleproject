import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/diary_state.dart';
import '../models/diary_entry.dart';
import '../models/theme_preset.dart';
import '../theme/app_theme.dart';
import '../theme/entry_typography.dart';
import 'entry_editor_screen.dart';

class HomeCalendarScreen extends StatefulWidget {
  final Function(int) onTabChange;

  const HomeCalendarScreen({
    super.key,
    required this.onTabChange,
  });

  @override
  State<HomeCalendarScreen> createState() => _HomeCalendarScreenState();
}

class _HomeCalendarScreenState extends State<HomeCalendarScreen> {
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime.now();
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
        1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final theme = diary.currentTheme;
    final selectedDate = diary.selectedDate;
    final selectedEntry = diary.getFirstEntryForDate(selectedDate);

    final dateFormat = DateFormat('MMMM d, y');
    final monthFormat = DateFormat('MMMM y');

    return Scaffold(
      backgroundColor: theme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.outlineVariant,
                              width: 0.8,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/Tala Arawan Star Monogram.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Tala Arawan',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.literata(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              color: theme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Search Library',
                        icon: const Icon(Icons.search_rounded),
                        color: theme.onSurfaceVariant,
                        onPressed: () => widget.onTabChange(1), // Go to Library
                      ),
                      GestureDetector(
                        onTap: () => widget.onTabChange(3), // Go to Profile
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: theme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Date Ribbon & Today Jump Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "TODAY'S REFLECTION",
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: theme.primaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(selectedDate),
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.literata(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: theme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      diary.setSelectedDate(DateTime.now());
                      setState(() {
                        _displayedMonth = DateTime.now();
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: theme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.outlineVariant,
                          width: 0.6,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.today_rounded,
                            size: 16,
                            color: theme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Today',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Scrapbook Calendar Card
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    decoration: BoxDecoration(
                      color: theme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: theme.outlineVariant,
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: theme.onSurface.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Month Navigator
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left_rounded),
                              color: theme.primaryContainer,
                              onPressed: _previousMonth,
                            ),
                            Text(
                              monthFormat.format(_displayedMonth),
                              style: GoogleFonts.literata(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: theme.onSurface,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.chevron_right_rounded),
                              color: theme.primaryContainer,
                              onPressed: _nextMonth,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Days of Week Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                              .map(
                                (day) => SizedBox(
                                  width: 36,
                                  child: Center(
                                    child: Text(
                                      day,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: theme.onSurfaceVariant
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),

                        // Grid of Month Days
                        _buildCalendarGrid(context, diary, theme),
                      ],
                    ),
                  ),

                  // Decorative Scrapbook Tape on Top
                  Positioned(
                    top: -10,
                    child: ScrapbookTape(
                      width: 100,
                      height: 20,
                      angle: 0.02,
                      color: theme.accentTape,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // "On This Day" Memory Card / Today Entry Preview
              _buildMemoryCard(context, diary, theme, selectedDate, selectedEntry),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.primaryContainer,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.edit_note_rounded),
        label: Text(
          selectedEntry != null ? "Edit Entry" : "Write Entry",
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => EntryEditorScreen(
                entry: selectedEntry,
                initialDate: selectedDate,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalendarGrid(BuildContext context, DiaryController diary, ThemePreset theme) {
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;

    final firstDayOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startingOffset = (firstDayOfMonth.weekday - 1) % 7;

    final totalSlots = ((startingOffset + daysInMonth + 6) ~/ 7) * 7;
    final today = DateTime.now();

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 4,
        childAspectRatio: 1.0,
      ),
      itemCount: totalSlots,
      itemBuilder: (context, index) {
        if (index < startingOffset || index >= startingOffset + daysInMonth) {
          return const SizedBox.shrink();
        }

        final dayNum = index - startingOffset + 1;
        final cellDate = DateTime(year, month, dayNum);

        final isSelected = cellDate.year == diary.selectedDate.year &&
            cellDate.month == diary.selectedDate.month &&
            cellDate.day == diary.selectedDate.day;

        final isToday = cellDate.year == today.year &&
            cellDate.month == today.month &&
            cellDate.day == today.day;

        final entriesOnDay = diary.getEntriesForDate(cellDate);
        final hasEntry = entriesOnDay.isNotEmpty;

        return GestureDetector(
          onTap: () {
            diary.setSelectedDate(cellDate);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.primaryContainer
                  : hasEntry
                      ? theme.surfaceContainerHighest
                      : Colors.transparent,
              shape: BoxShape.circle,
              border: isToday && !isSelected
                  ? Border.all(
                      color: theme.primaryContainer,
                      width: 1.5,
                    )
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: isSelected || hasEntry || isToday
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? Colors.white
                        : hasEntry
                            ? theme.primary
                            : theme.onSurface,
                  ),
                ),
                if (hasEntry && !isSelected)
                  Positioned(
                    bottom: 3,
                    child: Text(
                      entriesOnDay.first.moodEmoji,
                      style: const TextStyle(fontSize: 8),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMemoryCard(
    BuildContext context,
    DiaryController diary,
    ThemePreset theme,
    DateTime selectedDate,
    DiaryEntry? entry,
  ) {
    final dateFormat = DateFormat('EEEE, MMMM d');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: entry != null ? entry.paperColor : theme.cardBackground,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.outlineVariant, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: theme.onSurface.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: entry != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: theme.secondaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                entry.moodEmoji,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                entry.moodLabel,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: theme.onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            entry.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: entry.isFavorite
                                ? const Color(0xFFBA1A1A)
                                : theme.onSurfaceVariant,
                            size: 20,
                          ),
                          onPressed: () {
                            diary.toggleFavorite(entry.id);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      entry.title,
                      style: EntryTypography.getTextStyle(
                        entry.fontStyle,
                        fontSize: entry.fontStyle == 'Caveat' ? 24 : 20,
                        fontWeight: FontWeight.bold,
                        color: theme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FormattedMarkdownText(
                      text: entry.body,
                      maxLines: 4,
                      baseStyle: EntryTypography.getTextStyle(
                        entry.fontStyle,
                        fontSize: entry.fontStyle == 'Caveat' ? 17 : 14,
                        height: 1.5,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (entry.stickers.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        children: entry.stickers
                            .map(
                              (s) => Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(s,
                                    style: const TextStyle(fontSize: 16)),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (ctx) => EntryEditorScreen(
                                  entry: entry,
                                  initialDate: selectedDate,
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: theme.primaryContainer,
                          ),
                          label: Text(
                            "Open Diary Page",
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.primaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: theme.primaryContainer.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: theme.primaryContainer,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "No entry written for ${dateFormat.format(selectedDate)}",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.literata(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Capture a quiet moment, a small joy, or an insightful thought from today.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => EntryEditorScreen(
                              initialDate: selectedDate,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        "Write for this day",
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.primaryContainer,
                        side: BorderSide(
                          color: theme.primaryContainer,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        // Scrapbook Corner Pin/Tape Accent
        Positioned(
          top: -6,
          right: 24,
          child: ScrapbookTape(
            width: 50,
            height: 16,
            angle: 0.05,
            color: theme.accentTape,
          ),
        ),
      ],
    );
  }
}
