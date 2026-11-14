import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../data/diary_state.dart';
import '../models/diary_entry.dart';
import '../theme/app_theme.dart';
import '../theme/entry_typography.dart';
import 'entry_editor_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final theme = diary.currentTheme;
    final entries = diary.filteredEntries;
    final selectedMood = diary.selectedMoodFilter;
    final isLibraryBlank = diary.entries.isEmpty;

    final dateFormat = DateFormat('MMM d, y');

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text(
          "Diary Library",
          style: GoogleFonts.literata(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: theme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  diary.setSearchQuery(val);
                },
                style: GoogleFonts.dmSans(fontSize: 14, color: theme.onSurface),
                decoration: InputDecoration(
                  hintText: "Search memories, feelings, keywords...",
                  hintStyle: GoogleFonts.dmSans(
                    color: theme.onSurfaceVariant.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: theme.primaryContainer,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            diary.setSearchQuery('');
                          },
                        )
                      : null,
                  fillColor: theme.surfaceContainerLow,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.outlineVariant,
                      width: 0.8,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.outlineVariant,
                      width: 0.8,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.primaryContainer,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // Mood Filter Chips Carousel
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: selectedMood == null,
                      label: Text(
                        "All Entries",
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: selectedMood == null
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: selectedMood == null
                              ? Colors.white
                              : theme.onSurface,
                        ),
                      ),
                      selectedColor: theme.primaryContainer,
                      backgroundColor: theme.surfaceContainerLow,
                      side: BorderSide(
                        color: selectedMood == null
                            ? theme.primaryContainer
                            : theme.outlineVariant,
                        width: 0.8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      onSelected: (_) => diary.setMoodFilter(null),
                    ),
                  ),
                  ...kMoodOptions.map((mood) {
                    final isSelected = selectedMood == mood.emoji;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        avatar: Text(
                          mood.emoji,
                          style: const TextStyle(fontSize: 13),
                        ),
                        label: Text(
                          mood.label,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected ? Colors.white : theme.onSurface,
                          ),
                        ),
                        selectedColor: theme.primaryContainer,
                        backgroundColor: theme.surfaceContainerLow,
                        side: BorderSide(
                          color: isSelected
                              ? theme.primaryContainer
                              : theme.outlineVariant,
                          width: 0.8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        onSelected: (val) {
                          diary.setMoodFilter(val ? mood.emoji : null);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Results Count & Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isLibraryBlank
                        ? "0 Memories (Blank Library)"
                        : "${entries.length} ${entries.length == 1 ? 'Memory' : 'Memories'} Found",
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // Entries List or Blank State
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: theme.primaryContainer.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isLibraryBlank
                                    ? Icons.auto_stories_rounded
                                    : Icons.search_off_rounded,
                                color: theme.primaryContainer,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              isLibraryBlank
                                  ? "Your Library is Blank"
                                  : "No matching memories found",
                              style: GoogleFonts.literata(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: theme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isLibraryBlank
                                  ? "You haven't written any diary entries yet. Start capturing your thoughts and memories today!"
                                  : "Try adjusting your search terms or mood filter to find past entries.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                color: theme.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (isLibraryBlank)
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (ctx) =>
                                          const EntryEditorScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.primaryContainer,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.edit_note_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  "Write First Memory",
                                  style: GoogleFonts.dmSans(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return _buildGalleryCard(
                          context,
                          diary,
                          entry,
                          dateFormat,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGalleryCard(
    BuildContext context,
    DiaryController diary,
    DiaryEntry entry,
    DateFormat dateFormat,
  ) {
    final theme = diary.currentTheme;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) =>
                EntryEditorScreen(entry: entry, initialDate: entry.date),
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: entry.paperColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.outlineVariant, width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: theme.onSurface.withValues(alpha: 0.05),
                  blurRadius: 14,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            entry.moodEmoji,
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            entry.moodLabel,
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      dateFormat.format(entry.date),
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  entry.title,
                  style: EntryTypography.getTextStyle(
                    entry.fontStyle,
                    fontSize: entry.fontStyle == 'Caveat' ? 22 : 18,
                    fontWeight: FontWeight.bold,
                    color: theme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                FormattedMarkdownText(
                  text: entry.body,
                  maxLines: 3,
                  baseStyle: EntryTypography.getTextStyle(
                    entry.fontStyle,
                    fontSize: entry.fontStyle == 'Caveat' ? 16 : 13,
                    height: 1.5,
                    color: theme.onSurfaceVariant,
                  ),
                ),
                if (entry.stickers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    children: entry.stickers
                        .map(
                          (s) => Text(s, style: const TextStyle(fontSize: 16)),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),

          // Washi tape accent on top right
          Positioned(
            top: -4,
            right: 28,
            child: ScrapbookTape(
              width: 50,
              height: 14,
              angle: 0.04,
              color: theme.accentTape,
            ),
          ),
        ],
      ),
    );
  }
}
