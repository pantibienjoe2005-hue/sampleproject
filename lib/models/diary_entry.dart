import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DiaryEntry {
  final String id;
  String title;
  String body;
  DateTime date;
  String moodEmoji;
  String moodLabel;
  Color paperColor;
  String paperPattern; // 'plain', 'lined', 'grid', 'dots'
  List<String> stickers;
  bool isFavorite;
  String fontStyle; // 'DM Sans', 'Literata', 'Caveat', 'Playfair Display'

  DiaryEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.moodEmoji = '☕',
    this.moodLabel = 'Morning Coffee',
    this.paperColor = const Color(0xFFFBF6F1),
    this.paperPattern = 'lined',
    this.stickers = const [],
    this.isFavorite = false,
    this.fontStyle = 'DM Sans',
  });

  DiaryEntry copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? date,
    String? moodEmoji,
    String? moodLabel,
    Color? paperColor,
    String? paperPattern,
    List<String>? stickers,
    bool? isFavorite,
    String? fontStyle,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      date: date ?? this.date,
      moodEmoji: moodEmoji ?? this.moodEmoji,
      moodLabel: moodLabel ?? this.moodLabel,
      paperColor: paperColor ?? this.paperColor,
      paperPattern: paperPattern ?? this.paperPattern,
      stickers: stickers ?? List.from(this.stickers),
      isFavorite: isFavorite ?? this.isFavorite,
      fontStyle: fontStyle ?? this.fontStyle,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'date': Timestamp.fromDate(date),
      'moodEmoji': moodEmoji,
      'moodLabel': moodLabel,
      'paperColor': paperColor.toARGB32(),
      'paperPattern': paperPattern,
      'stickers': stickers,
      'isFavorite': isFavorite,
      'fontStyle': fontStyle,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory DiaryEntry.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawDate = map['date'];
    DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final rawColor = map['paperColor'];
    final colorValue = rawColor is int ? rawColor : 0xFFFBF6F1;

    return DiaryEntry(
      id: (map['id'] as String?) ?? docId ?? '',
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      date: parsedDate,
      moodEmoji: (map['moodEmoji'] as String?) ?? '☕',
      moodLabel: (map['moodLabel'] as String?) ?? 'Morning Coffee',
      paperColor: Color(colorValue),
      paperPattern: (map['paperPattern'] as String?) ?? 'lined',
      stickers: List<String>.from(map['stickers'] ?? const []),
      isFavorite: (map['isFavorite'] as bool?) ?? false,
      fontStyle: (map['fontStyle'] as String?) ?? 'DM Sans',
    );
  }
}

class MoodOption {
  final String emoji;
  final String label;
  final Color color;

  const MoodOption({
    required this.emoji,
    required this.label,
    required this.color,
  });
}

const List<MoodOption> kMoodOptions = [
  MoodOption(emoji: '☕', label: 'Morning Coffee', color: Color(0xFF882908)),
  MoodOption(emoji: '☀️', label: 'Joyful & Bright', color: Color(0xFFD48B36)),
  MoodOption(emoji: '🌧️', label: 'Rainy & Cozy', color: Color(0xFF6B8061)),
  MoodOption(emoji: '🌱', label: 'Grounded & Calm', color: Color(0xFF4A7055)),
  MoodOption(emoji: '🌸', label: 'Grateful Bloom', color: Color(0xFFB8736E)),
  MoodOption(emoji: '🌙', label: 'Peaceful Night', color: Color(0xFF5B4B8A)),
  MoodOption(emoji: '💡', label: 'Inspired Mind', color: Color(0xFFD4A836)),
];

