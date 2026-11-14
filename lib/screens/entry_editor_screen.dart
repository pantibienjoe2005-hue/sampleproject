import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/diary_state.dart';
import '../models/diary_entry.dart';
import '../models/theme_preset.dart';
import '../theme/app_theme.dart';
import '../theme/entry_typography.dart';
import 'page_customizer_screen.dart';

class EntryEditorScreen extends StatefulWidget {
  final DiaryEntry? entry;
  final DateTime? initialDate;

  const EntryEditorScreen({
    super.key,
    this.entry,
    this.initialDate,
  });

  @override
  State<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends State<EntryEditorScreen> {
  late TextEditingController _titleController;
  late MarkdownTextEditingController _bodyController;
  late DateTime _entryDate;
  late MoodOption _selectedMood;
  Color? _customPaperColor;
  late String _paperPattern;
  late List<String> _stickers;
  late String _fontStyle;

  bool _isSaving = false;
  String _saveStatus = "All changes saved";

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    // Initial format is completely blank when creating a new entry
    _fontStyle = e?.fontStyle ?? 'DM Sans';
    _titleController = TextEditingController(text: e?.title ?? '');
    _bodyController = MarkdownTextEditingController(
      text: e?.body ?? '',
      baseStyleBuilder: () => EntryTypography.getTextStyle(
        _fontStyle,
        fontSize: _fontStyle == 'Caveat' ? 18.0 : 15.0,
        height: 1.6,
        color: const Color(0xFF2C2523),
      ),
    );
    _entryDate = e?.date ?? widget.initialDate ?? DateTime.now();

    _selectedMood = kMoodOptions.firstWhere(
      (m) => m.emoji == e?.moodEmoji,
      orElse: () => kMoodOptions.first,
    );

    _customPaperColor = e?.paperColor;
    _paperPattern = e?.paperPattern ?? 'lined';
    _stickers = e != null ? List<String>.from(e.stickers) : <String>[];

    _titleController.addListener(_onContentChanged);
    _bodyController.addListener(_onBodyChanged);
  }

  void _onContentChanged() {
    if (_saveStatus != "Editing...") {
      setState(() {
        _saveStatus = "Editing...";
      });
    }
  }

  void _onBodyChanged() {
    _onContentChanged();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final theme = DiaryProvider.of(context).currentTheme;
    final picked = await showDatePicker(
      context: context,
      initialDate: _entryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: theme.primaryContainer,
              onPrimary: Colors.white,
              surface: theme.cardBackground,
              onSurface: theme.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _entryDate = picked;
        _saveStatus = "Editing...";
      });
    }
  }

  void _saveEntry() {
    final theme = DiaryProvider.of(context).currentTheme;
    final titleText = _titleController.text.trim();
    final bodyText = _bodyController.text.trim();

    if (titleText.isEmpty && bodyText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Please write a title or reflection before saving.",
            style: GoogleFonts.dmSans(),
          ),
          backgroundColor: theme.primaryContainer,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _saveStatus = "Saving...";
    });

    final diary = DiaryProvider.of(context);
    final id = widget.entry?.id ??
        'entry-${DateTime.now().millisecondsSinceEpoch}';

    final updated = DiaryEntry(
      id: id,
      title: titleText.isEmpty ? "Untitled Entry" : titleText,
      body: bodyText,
      date: _entryDate,
      moodEmoji: _selectedMood.emoji,
      moodLabel: _selectedMood.label,
      paperColor: _customPaperColor ?? theme.cardBackground,
      paperPattern: _paperPattern,
      stickers: _stickers,
      isFavorite: widget.entry?.isFavorite ?? false,
      fontStyle: _fontStyle,
    );

    diary.saveEntry(updated);

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveStatus = "All changes saved";
        });
        Navigator.pop(context);
      }
    });
  }

  void _confirmDelete() {
    final theme = DiaryProvider.of(context).currentTheme;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Delete Entry?",
          style: GoogleFonts.literata(fontWeight: FontWeight.bold, color: theme.onSurface),
        ),
        content: Text(
          "This memory page will be permanently removed from your scrapbook.",
          style: GoogleFonts.dmSans(color: theme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              "Cancel",
              style: GoogleFonts.dmSans(color: theme.onSurfaceVariant),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (widget.entry != null) {
                DiaryProvider.of(context).deleteEntry(widget.entry!.id);
              }
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text("Delete", style: GoogleFonts.dmSans()),
          ),
        ],
      ),
    );
  }

  void _openCustomizer() async {
    final theme = DiaryProvider.of(context).currentTheme;
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (ctx) => PageCustomizerScreen(
          initialColor: _customPaperColor ?? theme.cardBackground,
          initialPattern: _paperPattern,
          initialStickers: _stickers,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _customPaperColor = result['color'] as Color;
        _paperPattern = result['pattern'] as String;
        _stickers = List<String>.from(result['stickers'] as List);
        _saveStatus = "Editing...";
      });
    }
  }

  void _addStickerDirect(String sticker) {
    setState(() {
      _stickers.add(sticker);
      _saveStatus = "Editing...";
    });
  }

  bool _isSelectionFormatted(String marker) {
    final text = _bodyController.text;
    final sel = _bodyController.selection;
    if (!sel.isValid || sel.start < 0 || sel.end < 0) return false;
    final mLen = marker.length;

    if (!sel.isCollapsed && sel.end <= text.length) {
      final selected = text.substring(sel.start, sel.end);
      if (selected.startsWith(marker) &&
          selected.endsWith(marker) &&
          selected.length >= mLen * 2) {
        return true;
      }
      if (sel.start >= mLen && sel.end + mLen <= text.length) {
        if (text.substring(sel.start - mLen, sel.start) == marker &&
            text.substring(sel.end, sel.end + mLen) == marker) {
          return true;
        }
      }
    }
    return false;
  }

  void _toggleFormat(String marker) {
    final text = _bodyController.text;
    final selection = _bodyController.selection;
    final mLen = marker.length;

    if (!selection.isValid || selection.start < 0 || selection.end < 0) {
      final placeholder = marker == '**' ? 'bold text' : 'italic text';
      final insertion = '$marker$placeholder$marker';
      final newText = text.isEmpty ? insertion : '$text $insertion';
      _bodyController.text = newText;
      _bodyController.selection = TextSelection(
        baseOffset: newText.length - marker.length - placeholder.length,
        extentOffset: newText.length - marker.length,
      );
      _onContentChanged();
      return;
    }

    final start = selection.start;
    final end = selection.end;

    if (start != end) {
      final selectedText = text.substring(start, end);

      final isDirectlyWrapped = selectedText.startsWith(marker) &&
          selectedText.endsWith(marker) &&
          selectedText.length >= mLen * 2;

      final isOuterWrapped = start >= mLen &&
          end + mLen <= text.length &&
          text.substring(start - mLen, start) == marker &&
          text.substring(end, end + mLen) == marker;

      if (isDirectlyWrapped) {
        final unwrapped = selectedText.substring(mLen, selectedText.length - mLen);
        final newText = text.replaceRange(start, end, unwrapped);
        _bodyController.value = TextEditingValue(
          text: newText,
          selection: TextSelection(baseOffset: start, extentOffset: start + unwrapped.length),
        );
      } else if (isOuterWrapped) {
        final newText = text.substring(0, start - mLen) +
            selectedText +
            text.substring(end + mLen);
        _bodyController.value = TextEditingValue(
          text: newText,
          selection: TextSelection(baseOffset: start - mLen, extentOffset: end - mLen),
        );
      } else {
        final wrapped = '$marker$selectedText$marker';
        final newText = text.replaceRange(start, end, wrapped);
        _bodyController.value = TextEditingValue(
          text: newText,
          selection: TextSelection(baseOffset: start + mLen, extentOffset: start + wrapped.length - mLen),
        );
      }
    } else {
      final placeholder = marker == '**' ? 'bold text' : 'italic text';
      final insertion = '$marker$placeholder$marker';
      final newText = text.replaceRange(start, end, insertion);
      _bodyController.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: start + mLen,
          extentOffset: start + mLen + placeholder.length,
        ),
      );
    }
    _onContentChanged();
  }

  void _insertPrefix(String prefix) {
    final text = _bodyController.text;
    final selection = _bodyController.selection;
    if (!selection.isValid || selection.start < 0) {
      _bodyController.text += '\n$prefix';
      _bodyController.selection = TextSelection.collapsed(offset: _bodyController.text.length);
      _onContentChanged();
      return;
    }

    final start = selection.start;
    final needsLeadingNewline = start > 0 && text[start - 1] != '\n';
    final insertion = '${needsLeadingNewline ? '\n' : ''}$prefix';
    final newText = text.replaceRange(start, selection.end, insertion);
    _bodyController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + insertion.length),
    );
    _onContentChanged();
  }

  void _showFontPicker(BuildContext context, ThemePreset theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.text_format_rounded,
                        color: theme.primaryContainer,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Journal Font Style",
                            style: GoogleFonts.literata(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.onSurface,
                            ),
                          ),
                          Text(
                            "Choose typography that reflects your memory's mood",
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: theme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...EntryTypography.presets.map((preset) {
                  final isSelected = _fontStyle == preset.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _fontStyle = preset.id;
                          _saveStatus = "Editing...";
                        });
                        Navigator.pop(ctx);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.primaryContainer.withValues(alpha: 0.08)
                              : theme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? theme.primaryContainer
                                : theme.outlineVariant,
                            width: isSelected ? 1.5 : 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      Text(
                                        preset.name,
                                        style: preset.fontBuilder(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: theme.onSurface,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.secondaryContainer,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          preset.tagline,
                                          style: GoogleFonts.dmSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: theme.onSecondaryContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    preset.description,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      color: theme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "“The quiet morning whispers new beginnings.”",
                                    style: preset.fontBuilder(
                                      fontSize: preset.id == 'Caveat' ? 17 : 13,
                                      fontStyle: FontStyle.italic,
                                      color: theme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: theme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = DiaryProvider.of(context).currentTheme;
    final dateFormat = DateFormat('MMMM d, y');
    final activePaperColor = _customPaperColor ?? theme.cardBackground;

    final isBoldActive = _isSelectionFormatted('**');
    final isItalicActive = _isSelectionFormatted('*');

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: theme.surface,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: theme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.entry == null ? "New Entry" : "Edit Entry",
          style: GoogleFonts.literata(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: theme.onSurface,
          ),
        ),
        actions: [
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _saveStatus == "All changes saved"
                      ? Icons.check_circle_outline_rounded
                      : Icons.sync_rounded,
                  size: 14,
                  color: _saveStatus == "All changes saved"
                      ? AppColors.success
                      : theme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  _saveStatus,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: theme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveEntry,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryContainer,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                "Save",
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Date, Font Style & Page Customizer Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: theme.surfaceContainerLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_month_rounded,
                                  size: 16,
                                  color: theme.primaryContainer,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    dateFormat.format(_entryDate),
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: theme.primaryContainer,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_drop_down,
                                  size: 18,
                                  color: theme.primaryContainer,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: "Font Style: $_fontStyle",
                            onPressed: () => _showFontPicker(context, theme),
                            icon: Icon(
                              Icons.text_fields_rounded,
                              size: 18,
                              color: theme.primary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _openCustomizer,
                            icon: Icon(
                              Icons.palette_outlined,
                              size: 16,
                              color: theme.primary,
                            ),
                            label: Text(
                              "Paper",
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: theme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Horizontal Mood Chip Selector
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kMoodOptions.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final mood = kMoodOptions[index];
                        final isSelected = mood.emoji == _selectedMood.emoji;
                        return ChoiceChip(
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) {
                              setState(() {
                                _selectedMood = mood;
                                _saveStatus = "Editing...";
                              });
                            }
                          },
                          avatar: Text(
                            mood.emoji,
                            style: const TextStyle(fontSize: 14),
                          ),
                          label: Text(
                            mood.label,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Colors.white
                                  : theme.onSurface,
                            ),
                          ),
                          selectedColor: theme.primaryContainer,
                          backgroundColor: theme.secondaryContainer,
                          side: BorderSide(
                            color: isSelected
                                ? theme.primaryContainer
                                : theme.outlineVariant,
                            width: 0.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Journal Page Area
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: activePaperColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.outlineVariant, width: 0.8),
                  boxShadow: [
                    BoxShadow(
                      color: theme.onSurface.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Paper Background Texture / Lined Notebook pattern
                    if (_paperPattern == 'lined')
                      Positioned.fill(
                        child: CustomPaint(
                          painter: LinedPaperPainter(lineColor: theme.outline),
                        ),
                      )
                    else if (_paperPattern == 'grid')
                      Positioned.fill(
                        child: CustomPaint(
                          painter: GridPaperPainter(gridColor: theme.outline),
                        ),
                      ),

                    // Washi Tape Decoration Top-Center
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: ScrapbookTape(
                          width: 80,
                          height: 18,
                          angle: -0.02,
                          color: theme.accentTape,
                        ),
                      ),
                    ),

                    // Editor Inputs
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 36, 20, 16),
                      child: Column(
                        children: [
                          TextField(
                            controller: _titleController,
                            style: EntryTypography.getTextStyle(
                              _fontStyle,
                              fontSize: _fontStyle == 'Caveat' ? 26 : 22,
                              fontWeight: FontWeight.bold,
                              color: theme.onSurface,
                            ),
                            decoration: InputDecoration(
                              hintText: "Entry Title...",
                              hintStyle: EntryTypography.getTextStyle(
                                _fontStyle,
                                fontSize: _fontStyle == 'Caveat' ? 26 : 22,
                                fontWeight: FontWeight.bold,
                                color: theme.onSurfaceVariant.withValues(alpha: 0.4),
                              ),
                              fillColor: Colors.transparent,
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                          Divider(
                            color: theme.outlineVariant,
                            thickness: 0.6,
                            height: 20,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _bodyController,
                              maxLines: null,
                              expands: true,
                              textAlignVertical: TextAlignVertical.top,
                              style: EntryTypography.getTextStyle(
                                _fontStyle,
                                fontSize: _fontStyle == 'Caveat' ? 18 : 15,
                                height: 1.6,
                                color: theme.onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    "Write about your day, memories, gratitude, or feelings here...\nTip: Select words and tap Bold or Italic to style them!",
                                hintStyle: EntryTypography.getTextStyle(
                                  _fontStyle,
                                  fontSize: _fontStyle == 'Caveat' ? 18 : 15,
                                  color: theme.onSurfaceVariant.withValues(alpha: 0.4),
                                ),
                                fillColor: Colors.transparent,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),

                          // Stickers attached to page
                          if (_stickers.isNotEmpty) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: _stickers.map((s) {
                                  return Chip(
                                    label: Text(s,
                                        style: const TextStyle(fontSize: 18)),
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.7),
                                    side: BorderSide.none,
                                    padding: EdgeInsets.zero,
                                    deleteIcon: const Icon(Icons.close,
                                        size: 14, color: Colors.grey),
                                    onDeleted: () {
                                      setState(() {
                                        _stickers.remove(s);
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quick Formatting & Sticker Bottom Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  // Bold Button with Smart Wrap & Active State
                  Tooltip(
                    message: 'Bold (**bold**)',
                    child: InkWell(
                      onTap: () => _toggleFormat('**'),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isBoldActive
                              ? theme.primaryContainer.withValues(alpha: 0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: isBoldActive
                              ? Border.all(color: theme.primaryContainer, width: 1)
                              : null,
                        ),
                        child: Icon(
                          Icons.format_bold_rounded,
                          size: 20,
                          color: isBoldActive
                              ? theme.primaryContainer
                              : theme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Italic Button with Smart Wrap & Active State
                  Tooltip(
                    message: 'Italic (*italic*)',
                    child: InkWell(
                      onTap: () => _toggleFormat('*'),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isItalicActive
                              ? theme.primaryContainer.withValues(alpha: 0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: isItalicActive
                              ? Border.all(color: theme.primaryContainer, width: 1)
                              : null,
                        ),
                        child: Icon(
                          Icons.format_italic_rounded,
                          size: 20,
                          color: isItalicActive
                              ? theme.primaryContainer
                              : theme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Quick Font Style Chooser Pill
                  InkWell(
                    onTap: () => _showFontPicker(context, theme),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.outlineVariant,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.text_format_rounded,
                            size: 15,
                            color: theme.primaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _fontStyle,
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.onSecondaryContainer,
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 16,
                            color: theme.onSecondaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),

                  IconButton(
                    icon: Icon(Icons.format_list_bulleted_rounded,
                        size: 20, color: theme.onSurface),
                    tooltip: 'Bullet List',
                    onPressed: () => _insertPrefix('• '),
                  ),
                  IconButton(
                    icon: Icon(Icons.format_quote_rounded,
                        size: 20, color: theme.onSurface),
                    tooltip: 'Quote',
                    onPressed: () => _insertPrefix('"Quote here"'),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_reaction_outlined,
                        size: 20, color: theme.primaryContainer),
                    tooltip: 'Add Sticker',
                    onPressed: () => _showQuickStickerSheet(context, theme),
                  ),
                  const Spacer(),
                  if (widget.entry != null)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFBA1A1A),
                        size: 20,
                      ),
                      tooltip: 'Delete Entry',
                      onPressed: _confirmDelete,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickStickerSheet(BuildContext context, ThemePreset theme) {
    const quickStickers = [
      '☕', '🌸', '✨', '🍃', '☀️', '🌧️', '🍂', '🕯️', '🕊️', '💌', '🎨', '⭐'
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add Scrapbook Sticker",
                style: GoogleFonts.literata(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: quickStickers.map((sticker) {
                  return InkWell(
                    onTap: () {
                      _addStickerDirect(sticker);
                      Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.outlineVariant,
                          width: 0.6,
                        ),
                      ),
                      child: Text(
                        sticker,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class LinedPaperPainter extends CustomPainter {
  final Color? lineColor;

  LinedPaperPainter({this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final color = lineColor ?? const Color(0xFF8B716A);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;

    const lineSpacing = 32.0;
    const startY = 75.0;

    for (double y = startY; y < size.height - 20; y += lineSpacing) {
      canvas.drawLine(Offset(20, y), Offset(size.width - 20, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GridPaperPainter extends CustomPainter {
  final Color? gridColor;

  GridPaperPainter({this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final color = gridColor ?? const Color(0xFF8B716A);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..strokeWidth = 0.8;

    const spacing = 24.0;

    for (double x = 20; x < size.width - 20; x += spacing) {
      canvas.drawLine(Offset(x, 40), Offset(x, size.height - 20), paint);
    }

    for (double y = 40; y < size.height - 20; y += spacing) {
      canvas.drawLine(Offset(20, y), Offset(size.width - 20, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
