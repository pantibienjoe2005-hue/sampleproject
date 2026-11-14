import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/diary_state.dart';
import '../models/theme_preset.dart';
import '../theme/app_theme.dart';
import 'entry_editor_screen.dart';

class PageCustomizerScreen extends StatefulWidget {
  final Color initialColor;
  final String initialPattern;
  final List<String> initialStickers;

  const PageCustomizerScreen({
    super.key,
    required this.initialColor,
    required this.initialPattern,
    required this.initialStickers,
  });

  @override
  State<PageCustomizerScreen> createState() => _PageCustomizerScreenState();
}

class _PageCustomizerScreenState extends State<PageCustomizerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Color _selectedColor;
  late String _selectedPattern;
  late List<String> _stickers;

  static const List<Color> _paperColors = [
    Color(0xFFFBF6F1), // Cream
    Color(0xFFFFF8ED), // Warm Ivory
    Color(0xFFF5EEDB), // Vintage Paper
    Color(0xFFEDE3D0), // Parchment
    Color(0xFFFBE8E0), // Peach Tint
    Color(0xFFF4D2CF), // Soft Rose
    Color(0xFFDAE5D4), // Soft Sage
    Color(0xFFE0F2FE), // Soft Sky
    Color(0xFFE4DCF7), // Soft Lavender
    Color(0xFFFEF3C7), // Vanilla Butter
  ];

  static const List<Map<String, String>> _patterns = [
    {'id': 'plain', 'name': 'Plain Paper'},
    {'id': 'lined', 'name': 'Notebook Lined'},
    {'id': 'grid', 'name': 'Dot / Grid'},
  ];

  static const List<String> _availableStickers = [
    '☕', '🌸', '✨', '🍃', '☀️', '🌧️', '🍂', '🕯️', '🕊️', '💌', '🎨', '⭐',
    '📖', '🌿', '🍯', '🧸', '🧶', '🪴', '🌻', '🌙', '🌊', '🍄', '🍓', '🍰'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _selectedColor = widget.initialColor;
    _selectedPattern = widget.initialPattern;
    _stickers = List.from(widget.initialStickers);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _surpriseMe() {
    final theme = DiaryProvider.of(context).currentTheme;
    final random = Random();
    setState(() {
      _selectedColor = _paperColors[random.nextInt(_paperColors.length)];
      _selectedPattern = _patterns[random.nextInt(_patterns.length)]['id']!;
      _stickers = [
        _availableStickers[random.nextInt(_availableStickers.length)],
        _availableStickers[random.nextInt(_availableStickers.length)],
      ];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Surprise style applied!",
          style: GoogleFonts.dmSans(),
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: theme.primaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final theme = diary.currentTheme;

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text(
          "Page Customizer",
          style: GoogleFonts.literata(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: theme.onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _surpriseMe,
            child: Row(
              children: [
                Icon(Icons.auto_awesome_rounded,
                    size: 16, color: theme.primaryContainer),
                const SizedBox(width: 4),
                Text(
                  "Surprise me",
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w600,
                    color: theme.primaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Live Preview Card
            Container(
              height: 200,
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.outlineVariant, width: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: theme.onSurface.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  if (_selectedPattern == 'lined')
                    Positioned.fill(
                      child: CustomPaint(
                        painter: LinedPaperPainter(lineColor: theme.outline),
                      ),
                    )
                  else if (_selectedPattern == 'grid')
                    Positioned.fill(
                      child: CustomPaint(
                        painter: GridPaperPainter(gridColor: theme.outline),
                      ),
                    ),

                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ScrapbookTape(
                        width: 70,
                        height: 16,
                        color: theme.accentTape,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          "Live Scrapbook Preview",
                          style: GoogleFonts.literata(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: theme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "This is how your diary entry will look with the chosen paper tint, background pattern, and decorative stickers.",
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: theme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(),
                        if (_stickers.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            children: _stickers
                                .map((s) => Text(s,
                                    style: const TextStyle(fontSize: 22)))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab Navigation (Background, Stickers, Themes)
            TabBar(
              controller: _tabController,
              labelColor: theme.primaryContainer,
              unselectedLabelColor: theme.onSurfaceVariant,
              indicatorColor: theme.primaryContainer,
              indicatorWeight: 2.5,
              labelStyle: GoogleFonts.dmSans(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              unselectedLabelStyle: GoogleFonts.dmSans(fontSize: 13),
              tabs: const [
                Tab(icon: Icon(Icons.texture_rounded), text: "Background"),
                Tab(icon: Icon(Icons.sticky_note_2_outlined), text: "Stickers"),
                Tab(icon: Icon(Icons.palette_outlined), text: "Theme Presets"),
              ],
            ),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // 1. Background Tab
                  _buildBackgroundTab(theme),

                  // 2. Stickers Tab
                  _buildStickersTab(theme),

                  // 3. Theme Presets Tab
                  _buildPresetsTab(theme),
                ],
              ),
            ),

            // Bottom Buttons (Cancel & Apply)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.surfaceContainerLow,
                border: Border(
                  top: BorderSide(
                    color: theme.outlineVariant,
                    width: 0.6,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: theme.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'color': _selectedColor,
                          'pattern': _selectedPattern,
                          'stickers': _stickers,
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryContainer,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        "Apply Look",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundTab(ThemePreset theme) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          "PAPER TINT",
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: theme.primaryContainer,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _paperColors.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final color = _paperColors[i];
              final isSelected = color == _selectedColor;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = color),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? theme.primaryContainer
                          : theme.outlineVariant,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                  child: isSelected
                      ? Icon(Icons.check,
                          color: theme.primaryContainer, size: 20)
                      : null,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "PAPER PATTERN",
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: theme.primaryContainer,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: _patterns.map((pat) {
            final isSelected = pat['id'] == _selectedPattern;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedPattern = pat['id']!),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.primaryContainer
                        : theme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? theme.primaryContainer
                          : theme.outlineVariant,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      pat['name']!,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : theme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStickersTab(ThemePreset theme) {
    return GridView.builder(
      padding: const EdgeInsets.all(18),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: _availableStickers.length,
      itemBuilder: (context, i) {
        final sticker = _availableStickers[i];
        final isAdded = _stickers.contains(sticker);
        return InkWell(
          onTap: () {
            setState(() {
              if (isAdded) {
                _stickers.remove(sticker);
              } else {
                _stickers.add(sticker);
              }
            });
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: isAdded
                  ? theme.secondaryContainer
                  : theme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isAdded
                    ? theme.primaryContainer
                    : theme.outlineVariant,
                width: isAdded ? 1.5 : 0.8,
              ),
            ),
            child: Center(
              child: Text(
                sticker,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPresetsTab(ThemePreset theme) {
    return ListView.separated(
      padding: const EdgeInsets.all(18),
      itemCount: kThemePresets.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final preset = kThemePresets[i];
        return InkWell(
          onTap: () {
            setState(() {
              _selectedColor = preset.cardBackground;
              _selectedPattern = 'lined';
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Selected style: ${preset.name}"),
                duration: const Duration(milliseconds: 800),
                backgroundColor: theme.primaryContainer,
              ),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: preset.cardBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: preset.outlineVariant, width: 0.8),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: preset.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.name,
                        style: GoogleFonts.literata(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: preset.onSurface,
                        ),
                      ),
                      Text(
                        preset.description,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: preset.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: preset.onSurfaceVariant),
              ],
            ),
          ),
        );
      },
    );
  }
}
