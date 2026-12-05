import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/diary_entry.dart';
import '../models/theme_preset.dart';

class DiaryController extends ChangeNotifier {
  DateTime _selectedDate = DateTime.now();
  ThemePreset _currentTheme = kThemePresets.first;
  String _searchQuery = '';
  String? _selectedMoodFilter;

  final List<DiaryEntry> _entries = [];

  // Database & Auth state
  bool _isGuest = false;
  bool _isSyncing = false;
  String? _userId;
  String _displayName = 'Maria Tala';
  String _username = 'maria_tala';
  String _email = '';
  String _memberSince = 'Guest Session';
  bool _dailyReminder = true;
  bool _pinLock = false;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _entriesSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  DiaryController() {
    _initAuthListener();
  }

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  DateTime get selectedDate => _selectedDate;
  ThemePreset get currentTheme => _currentTheme;
  String get searchQuery => _searchQuery;
  String? get selectedMoodFilter => _selectedMoodFilter;
  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  bool get isGuest => _isGuest;
  bool get isSyncing => _isSyncing;
  bool get isAuthenticated => _userId != null && !_isGuest;
  String? get userId => _userId;
  String get displayName => _displayName;
  String get username => _username;
  String get email => _email;
  String get memberSince => _memberSince;
  bool get dailyReminder => _dailyReminder;
  bool get pinLock => _pinLock;

  void _initAuthListener() {
    if (!_isFirebaseReady) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _onUserSignedIn(currentUser);
    }

    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _onUserSignedIn(user);
      } else if (!_isGuest) {
        _clearUserStreams();
        _userId = null;
        _entries.clear();
        notifyListeners();
      }
    });
  }

  void _onUserSignedIn(User user) {
    if (_userId == user.uid && _entriesSub != null) return;
    _clearUserStreams();

    _userId = user.uid;
    _isGuest = false;
    _email = user.email ?? '';
    _displayName = (user.displayName != null && user.displayName!.trim().isNotEmpty)
        ? user.displayName!.trim()
        : (_email.contains('@') ? _email.split('@').first : 'Diary Keeper');
    _username = _email.contains('@')
        ? _email.split('@').first.toLowerCase()
        : 'tala_keeper';
    _memberSince = user.metadata.creationTime != null
        ? 'Member since ${DateFormat('MMM y').format(user.metadata.creationTime!)}'
        : 'Cloud Synced';
    _isSyncing = true;
    notifyListeners();

    final firestore = FirebaseFirestore.instance;
    final userDocRef = firestore.collection('users').doc(user.uid);

    // Real-time listener for user profile & theme preferences
    _profileSub = userDocRef.snapshots().listen(
      (snapshot) {
        final data = snapshot.data();
        if (data != null) {
          final name = data['displayName'] as String?;
          final handle = data['username'] as String?;
          final themeId = data['themeId'] as String?;
          final reminder = data['dailyReminder'] as bool?;
          final pin = data['pinLock'] as bool?;

          if (name != null && name.trim().isNotEmpty) {
            _displayName = name.trim();
          }
          if (handle != null && handle.trim().isNotEmpty) {
            _username = handle.trim();
          }
          if (themeId != null) {
            _currentTheme = kThemePresets.firstWhere(
              (t) => t.id == themeId,
              orElse: () => _currentTheme,
            );
          }
          if (reminder != null) _dailyReminder = reminder;
          if (pin != null) _pinLock = pin;
          notifyListeners();
        }
      },
      onError: (e) {
        debugPrint('Firestore profile stream error: $e');
      },
    );

    // Real-time listener for diary entries
    _entriesSub = userDocRef
        .collection('entries')
        .orderBy('date', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _entries
          ..clear()
          ..addAll(
            snapshot.docs.map(
              (doc) => DiaryEntry.fromMap(doc.data(), docId: doc.id),
            ),
          );
        _isSyncing = false;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Firestore entries stream error: $e');
        _isSyncing = false;
        notifyListeners();
      },
    );
  }

  void _clearUserStreams() {
    _entriesSub?.cancel();
    _entriesSub = null;
    _profileSub?.cancel();
    _profileSub = null;
  }

  void enterGuestMode() {
    _clearUserStreams();
    _isGuest = true;
    _userId = null;
    _displayName = 'Guest Keeper';
    _username = 'guest_mode';
    _email = '';
    _memberSince = 'Local Session';
    notifyListeners();
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (!_isFirebaseReady) {
      return 'Firebase is not initialized on this device.';
    }
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (cred.user != null) {
        _onUserSignedIn(cred.user!);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return _friendlyAuthError(e);
    } catch (e) {
      return 'Unable to sign in. Please try again.';
    }
  }

  Future<String?> signUp({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) async {
    if (!_isFirebaseReady) {
      return 'Firebase is not initialized on this device.';
    }
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        final fullName = '${firstName.trim()} ${lastName.trim()}'.trim();
        await user.updateDisplayName(fullName);

        final cleanHandle = username.trim().replaceAll('@', '');
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'displayName': fullName,
          'username': cleanHandle,
          'email': email.trim(),
          'themeId': _currentTheme.id,
          'dailyReminder': _dailyReminder,
          'pinLock': _pinLock,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        _displayName = fullName;
        _username = cleanHandle;
        _onUserSignedIn(user);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return _friendlyAuthError(e);
    } catch (e) {
      return 'Unable to create account. Please try again.';
    }
  }

  Future<void> signOut() async {
    _clearUserStreams();
    _isGuest = false;
    _userId = null;
    _entries.clear();
    _displayName = 'Maria Tala';
    _username = 'maria_tala';
    _email = '';
    if (_isFirebaseReady) {
      await FirebaseAuth.instance.signOut();
    }
    notifyListeners();
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Incorrect email or password. Please check your credentials.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'An account already exists with that email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setTheme(ThemePreset theme) {
    _currentTheme = theme;
    notifyListeners();

    if (_isFirebaseReady && _userId != null && !_isGuest) {
      FirebaseFirestore.instance.collection('users').doc(_userId).set({
        'themeId': theme.id,
      }, SetOptions(merge: true)).catchError((e) {
        debugPrint('Failed to sync theme to Firestore: $e');
      });
    }
  }

  void updatePreferences({bool? dailyReminder, bool? pinLock}) {
    if (dailyReminder != null) _dailyReminder = dailyReminder;
    if (pinLock != null) _pinLock = pinLock;
    notifyListeners();

    if (_isFirebaseReady && _userId != null && !_isGuest) {
      FirebaseFirestore.instance.collection('users').doc(_userId).set({
        'dailyReminder': _dailyReminder,
        'pinLock': _pinLock,
      }, SetOptions(merge: true)).catchError((e) {
        debugPrint('Failed to sync preferences to Firestore: $e');
      });
    }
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

    if (_isFirebaseReady && _userId != null && !_isGuest) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('entries')
          .doc(entry.id)
          .set(entry.toMap(), SetOptions(merge: true))
          .catchError((e) {
        debugPrint('Failed to save entry to Firestore: $e');
      });
    }
  }

  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();

    if (_isFirebaseReady && _userId != null && !_isGuest) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('entries')
          .doc(id)
          .delete()
          .catchError((e) {
        debugPrint('Failed to delete entry from Firestore: $e');
      });
    }
  }

  void toggleFavorite(String id) {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index >= 0) {
      final item = _entries[index];
      final nextFavorite = !item.isFavorite;
      _entries[index] = item.copyWith(isFavorite: nextFavorite);
      notifyListeners();

      if (_isFirebaseReady && _userId != null && !_isGuest) {
        FirebaseFirestore.instance
            .collection('users')
            .doc(_userId)
            .collection('entries')
            .doc(id)
            .update({'isFavorite': nextFavorite}).catchError((e) {
          debugPrint('Failed to toggle favorite in Firestore: $e');
        });
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _clearUserStreams();
    super.dispose();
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
