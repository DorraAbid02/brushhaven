import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../utils/platform_storage.dart';

/// Persists authentication, profile, app settings, gallery artworks, daily streaks, and events
/// via Android's built-in SharedPreferences and app files directory (with test fallback).
class AppStateController extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('com.coloring.app/storage');

  static const _kCurrentUserKey = 'cs_current_user_v1';
  static const _kAccountsMapKey = 'cs_accounts_map_v1';
  static const _kSettingsKey = 'cs_settings_v1';
  static const _kGalleryKey = 'cs_gallery_v1';
  static const _kCompletedChallengesKey = 'cs_completed_challenges_v1';
  static const _kStreakCountKey = 'cs_streak_count_v1';
  static const _kLastChallengeDateKey = 'cs_last_challenge_date_v1';
  static const _kJoinedEventsKey = 'cs_joined_events_v1';
  static const _kEventMilestonesKey = 'cs_event_milestones_v1';

  bool _initialized = false;
  String? _filesDirPath;

  UserAccount? _currentUser;
  final Map<String, UserAccount> _registeredAccounts = {};
  AppSettings _settings = const AppSettings();
  final List<GalleryArtwork> _gallery = [];
  final Map<String, Uint8List> _inMemoryImages = {};

  final Set<String> _completedChallengeDays = {};
  int _streakCount = 0;
  String? _lastChallengeDate;

  final Set<String> _joinedEvents = {};
  final Map<String, Set<int>> _eventMilestones = {};

  bool get isInitialized => _initialized;
  bool get isSignedIn => _currentUser != null;
  UserAccount? get currentUser => _currentUser;
  AppSettings get settings => _settings;
  List<GalleryArtwork> get gallery => List.unmodifiable(_gallery);
  int get streakCount => _streakCount;
  Set<String> get joinedEvents => Set.unmodifiable(_joinedEvents);

  static String todayDateKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  bool get isTodayChallengeCompleted =>
      _completedChallengeDays.contains(todayDateKey());

  bool isEventJoined(String eventId) => _joinedEvents.contains(eventId);

  Set<int> completedMilestonesForEvent(String eventId) =>
      _eventMilestones[eventId] ?? const {};

  Future<String?> _getString(String key) async {
    if (kIsWeb) {
      return readWebStorageString(key);
    }
    try {
      return await _channel.invokeMethod<String>('getString', {'key': key});
    } catch (_) {
      return null;
    }
  }

  Future<void> _setString(String key, String value) async {
    if (kIsWeb) {
      await writeWebStorageString(key, value);
      return;
    }
    try {
      await _channel.invokeMethod<bool>('setString', {'key': key, 'value': value});
    } catch (_) {}
  }

  Future<void> _removeKey(String key) async {
    if (kIsWeb) {
      await removeWebStorageKey(key);
      return;
    }
    try {
      await _channel.invokeMethod<bool>('remove', {'key': key});
    } catch (_) {}
  }

  Future<void> init() async {
    if (_initialized) return;
    if (!kIsWeb) {
      try {
        _filesDirPath = await _channel.invokeMethod<String>('getFilesDir');
      } catch (_) {}
    }
    try {
      await _loadFromStorage();
    } catch (_) {
      // Allows widget tests without platform channels to still run cleanly.
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _loadFromStorage() async {
    final accountsRaw = await _getString(_kAccountsMapKey);
    if (accountsRaw != null) {
      final decoded = jsonDecode(accountsRaw) as Map<String, dynamic>;
      decoded.forEach((email, val) {
        _registeredAccounts[email] =
            UserAccount.fromJson(val as Map<String, dynamic>);
      });
    }

    final userRaw = await _getString(_kCurrentUserKey);
    if (userRaw != null) {
      _currentUser = UserAccount.fromJson(
        jsonDecode(userRaw) as Map<String, dynamic>,
      );
    }

    final settingsRaw = await _getString(_kSettingsKey);
    if (settingsRaw != null) {
      _settings = AppSettings.fromJson(
        jsonDecode(settingsRaw) as Map<String, dynamic>,
      );
    }

    final galleryRaw = await _getString(_kGalleryKey);
    if (galleryRaw != null) {
      final list = jsonDecode(galleryRaw) as List<dynamic>;
      _gallery
        ..clear()
        ..addAll(
          list.map((e) => GalleryArtwork.fromJson(e as Map<String, dynamic>)),
        );
      if (kIsWeb) {
        for (final art in _gallery) {
          final b64 = await _getString('cs_img_${art.id}');
          if (b64 != null && b64.isNotEmpty) {
            try {
              _inMemoryImages[art.id] = base64Decode(b64);
            } catch (_) {}
          }
        }
      }
    }

    final completedRaw = await _getString(_kCompletedChallengesKey);
    if (completedRaw != null) {
      final list = (jsonDecode(completedRaw) as List<dynamic>).cast<String>();
      _completedChallengeDays
        ..clear()
        ..addAll(list);
    }

    final streakRaw = await _getString(_kStreakCountKey);
    _streakCount = int.tryParse(streakRaw ?? '') ?? 0;
    _lastChallengeDate = await _getString(_kLastChallengeDateKey);

    final joinedRaw = await _getString(_kJoinedEventsKey);
    if (joinedRaw != null) {
      final list = (jsonDecode(joinedRaw) as List<dynamic>).cast<String>();
      _joinedEvents
        ..clear()
        ..addAll(list);
    }

    final milestoneRaw = await _getString(_kEventMilestonesKey);
    if (milestoneRaw != null) {
      final map = jsonDecode(milestoneRaw) as Map<String, dynamic>;
      _eventMilestones.clear();
      map.forEach((k, v) {
        _eventMilestones[k] = (v as List<dynamic>).cast<int>().toSet();
      });
    }
  }

  Future<void> _saveUserPrefs() async {
    if (_currentUser == null) {
      await _removeKey(_kCurrentUserKey);
    } else {
      await _setString(_kCurrentUserKey, jsonEncode(_currentUser!.toJson()));
    }
    final encodedMap = <String, dynamic>{};
    _registeredAccounts.forEach((k, v) => encodedMap[k] = v.toJson());
    await _setString(_kAccountsMapKey, jsonEncode(encodedMap));
  }

  // ---------------------------------------------------------------------------
  // AUTHENTICATION & ACCOUNT
  // ---------------------------------------------------------------------------

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required int avatarColorValue,
    required int avatarIconIndex,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.length < 2) {
      return 'Please enter your name (at least 2 characters).';
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 4) {
      return 'Password must be at least 4 characters.';
    }
    if (_registeredAccounts.containsKey(cleanEmail)) {
      return 'An account with this email already exists. Please sign in instead.';
    }

    final account = UserAccount(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      password: password,
      bio: 'Exploring colors, gradients & textures.',
      avatarColorValue: avatarColorValue,
      avatarIconIndex: avatarIconIndex,
      isGuest: false,
      joinedAtIso: DateTime.now().toIso8601String(),
    );

    _registeredAccounts[cleanEmail] = account;
    _currentUser = account;
    await _saveUserPrefs();
    notifyListeners();
    return null;
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      return 'Please enter both email and password.';
    }
    final existing = _registeredAccounts[cleanEmail];
    if (existing == null) {
      return 'No account found for $cleanEmail. Tap Sign Up to create one!';
    }
    if (existing.password != password) {
      return 'Incorrect password. Please try again.';
    }
    _currentUser = existing;
    await _saveUserPrefs();
    notifyListeners();
    return null;
  }

  Future<void> continueAsGuest() async {
    _currentUser = UserAccount(
      id: 'guest',
      name: 'Guest Artist',
      email: 'guest@brushhaven.local',
      password: '',
      bio: 'Trying out BrushHaven.',
      avatarColorValue: UserAccount.avatarColors.first.toARGB32(),
      avatarIconIndex: 0,
      isGuest: true,
      joinedAtIso: DateTime.now().toIso8601String(),
    );
    await _saveUserPrefs();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required int avatarColorValue,
    required int avatarIconIndex,
  }) async {
    final current = _currentUser;
    if (current == null) return;
    final updated = current.copyWith(
      name: name.trim().isEmpty ? current.name : name.trim(),
      bio: bio.trim(),
      avatarColorValue: avatarColorValue,
      avatarIconIndex: avatarIconIndex,
    );
    _currentUser = updated;
    if (!updated.isGuest) {
      _registeredAccounts[updated.email] = updated;
    }
    await _saveUserPrefs();
    notifyListeners();
  }

  Future<void> signOut() async {
    _currentUser = null;
    await _saveUserPrefs();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // SETTINGS
  // ---------------------------------------------------------------------------

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    await _setString(_kSettingsKey, jsonEncode(next.toJson()));
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // GALLERY
  // ---------------------------------------------------------------------------

  Uint8List? getInMemoryArtworkBytes(String id) => _inMemoryImages[id];

  Future<GalleryArtwork> saveArtworkToGallery({
    required Uint8List pngBytes,
    required int pageIndex,
    required String pageTitle,
    String sourceTag = 'studio',
  }) async {
    final id = 'art_${DateTime.now().millisecondsSinceEpoch}';
    String savedPath = '';
    if (!kIsWeb && _filesDirPath != null && _filesDirPath!.isNotEmpty) {
      savedPath = await saveGalleryImageFile(
        filesDirPath: _filesDirPath!,
        id: id,
        pngBytes: pngBytes,
      );
    }
    _inMemoryImages[id] = pngBytes;
    if (kIsWeb) {
      await _setString('cs_img_$id', base64Encode(pngBytes));
    }

    final artwork = GalleryArtwork(
      id: id,
      pageIndex: pageIndex,
      pageTitle: pageTitle,
      imagePath: savedPath,
      createdAtIso: DateTime.now().toIso8601String(),
      isFavorite: false,
      sourceTag: sourceTag,
    );
    _gallery.insert(0, artwork);
    await _persistGallery();
    notifyListeners();
    return artwork;
  }

  Future<void> toggleFavoriteArtwork(String id) async {
    final idx = _gallery.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    _gallery[idx] = _gallery[idx].copyWith(isFavorite: !_gallery[idx].isFavorite);
    await _persistGallery();
    notifyListeners();
  }

  Future<void> deleteArtwork(String id) async {
    final idx = _gallery.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    final removed = _gallery.removeAt(idx);
    _inMemoryImages.remove(id);
    if (kIsWeb) {
      await _removeKey('cs_img_$id');
    } else if (removed.imagePath.isNotEmpty) {
      await deleteGalleryImageFile(removed.imagePath);
    }
    await _persistGallery();
    notifyListeners();
  }

  Future<void> _persistGallery() async {
    final encoded = jsonEncode(_gallery.map((a) => a.toJson()).toList());
    await _setString(_kGalleryKey, encoded);
  }

  // ---------------------------------------------------------------------------
  // DAILY CHALLENGE & EVENTS
  // ---------------------------------------------------------------------------

  Future<void> markTodayChallengeCompleted() async {
    final today = todayDateKey();
    if (_completedChallengeDays.contains(today)) return;

    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    if (_lastChallengeDate == yesterdayKey) {
      _streakCount += 1;
    } else if (_lastChallengeDate != today) {
      _streakCount = 1;
    }
    _lastChallengeDate = today;
    _completedChallengeDays.add(today);

    await _setString(
        _kCompletedChallengesKey, jsonEncode(_completedChallengeDays.toList()));
    await _setString(_kStreakCountKey, '$_streakCount');
    await _setString(_kLastChallengeDateKey, today);
    notifyListeners();
  }

  Future<void> toggleJoinEvent(String eventId) async {
    if (_joinedEvents.contains(eventId)) {
      _joinedEvents.remove(eventId);
    } else {
      _joinedEvents.add(eventId);
      _eventMilestones.putIfAbsent(eventId, () => <int>{}).add(0);
    }
    await _persistEvents();
    notifyListeners();
  }

  Future<void> toggleEventMilestone(String eventId, int index) async {
    if (!_joinedEvents.contains(eventId)) {
      _joinedEvents.add(eventId);
      _eventMilestones.putIfAbsent(eventId, () => <int>{}).add(0);
    }
    final set = _eventMilestones.putIfAbsent(eventId, () => <int>{});
    if (set.contains(index)) {
      set.remove(index);
    } else {
      set.add(index);
    }
    await _persistEvents();
    notifyListeners();
  }

  Future<void> _persistEvents() async {
    await _setString(_kJoinedEventsKey, jsonEncode(_joinedEvents.toList()));
    final map = <String, dynamic>{};
    _eventMilestones.forEach((k, v) => map[k] = v.toList());
    await _setString(_kEventMilestonesKey, jsonEncode(map));
  }

  Future<void> resetAllProgress() async {
    for (final art in _gallery) {
      if (kIsWeb) {
        await _removeKey('cs_img_${art.id}');
      } else if (art.imagePath.isNotEmpty) {
        await deleteGalleryImageFile(art.imagePath);
      }
    }
    _gallery.clear();
    _inMemoryImages.clear();
    _completedChallengeDays.clear();
    _streakCount = 0;
    _lastChallengeDate = null;
    _joinedEvents.clear();
    _eventMilestones.clear();
    _settings = const AppSettings();

    await _removeKey(_kGalleryKey);
    await _removeKey(_kCompletedChallengesKey);
    await _removeKey(_kStreakCountKey);
    await _removeKey(_kLastChallengeDateKey);
    await _removeKey(_kJoinedEventsKey);
    await _removeKey(_kEventMilestonesKey);
    await _removeKey(_kSettingsKey);
    notifyListeners();
  }
}
