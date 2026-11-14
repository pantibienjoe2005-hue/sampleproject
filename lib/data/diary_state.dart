import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../models/theme_preset.dart';

class DiaryController extends ChangeNotifier {
  DateTime _selectedDate = DateTime.now();
  ThemePreset _currentTheme = kThemePresets.first;
  String _searchQuery = '';
  String? _selectedMoodFilter;

  final List<DiaryEntry> _entries = [];

  DateTime get selectedDate => _selectedDate;
  ThemePreset get currentTheme => _currentTheme;
  String get searchQuery => _searchQuery;
  String? get selectedMoodFilter => _selectedMoodFilter;
  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setTheme(ThemePreset theme) {
    _currentTheme = theme;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setMoodFilter(String? moodEmoji) {
    _selectedMoodFilter = moodEmoji;
    notifyListeners();
  }

  List<DiaryEntry> get filteredEntries {
    return _entries.where((entry) {
      final matchesQuery = _searchQuery.isEmpty ||
          entry.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          entry.body.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesMood = _selectedMoodFilter == null ||
          entry.moodEmoji == _selectedMoodFilter;
      return matchesQuery && matchesMood;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<DiaryEntry> getEntriesForDate(DateTime date) {
    return _entries.where((entry) {
      return entry.date.year == date.year &&
          entry.date.month == date.month &&
          entry.date.day == date.day;
    }).toList();
  }

  DiaryEntry? getFirstEntryForDate(DateTime date) {
    final list = getEntriesForDate(date);
    return list.isNotEmpty ? list.first : null;
  }

  void saveEntry(DiaryEntry entry) {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index >= 0) {
      _entries[index] = entry;
    } else {
      _entries.insert(0, entry);
    }
    notifyListeners();
  }

  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index >= 0) {
      final item = _entries[index];
      _entries[index] = item.copyWith(isFavorite: !item.isFavorite);
      notifyListeners();
    }
  }
}

class DiaryProvider extends InheritedNotifier<DiaryController> {
  const DiaryProvider({
    super.key,
    required DiaryController controller,
    required super.child,
  }) : super(notifier: controller);

  static DiaryController of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<DiaryProvider>();
    assert(provider != null, 'No DiaryProvider found in context');
    return provider!.notifier!;
  }
}

