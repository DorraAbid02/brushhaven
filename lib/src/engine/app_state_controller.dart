import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/stories_data.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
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
  static const _kPurchasedPagesKey = 'cs_purchased_pages_v1';
  static const _kColoredPagesKey = 'cs_colored_pages_v1';
  static const _kPurchasedFeaturesKey = 'cs_purchased_features_v1';
  static const _kFeatureExpiriesKey = 'cs_feature_expiries_v1';
  static const _kBookmarkedPagesKey = 'cs_bookmarked_pages_v1';
  static const _kFavoriteTemplatesKey = 'cs_favorite_templates_v1';
  static const _kPurchasedStoryPacksKey = 'cs_purchased_story_packs_v1';
  static const _kAppLanguageKey = 'cs_app_language_v1';
  static const _kSurfaceThemeKey = 'cs_surface_theme_v1';
  static const _kRememberMeKey = 'cs_remember_me_v1';
  static const _kUserScopingMigratedKey = 'cs_user_scoping_v2';

  static const List<String> _userScopedKeys = [
    _kSettingsKey,
    _kGalleryKey,
    _kCompletedChallengesKey,
    _kStreakCountKey,
    _kLastChallengeDateKey,
    _kJoinedEventsKey,
    _kEventMilestonesKey,
    _kPurchasedPagesKey,
    _kColoredPagesKey,
    _kPurchasedFeaturesKey,
    _kFeatureExpiriesKey,
    _kBookmarkedPagesKey,
    _kFavoriteTemplatesKey,
    _kPurchasedStoryPacksKey,
  ];

  bool _initialized = false;
  bool _rememberMe = true;
  bool _shouldShowPlansAfterAuth = false;
  String? _filesDirPath;

  UserAccount? _currentUser;
  final Map<String, UserAccount> _registeredAccounts = {};
  AppSettings _settings = const AppSettings();
  final List<GalleryArtwork> _gallery = [];
  final Map<String, Uint8List> _inMemoryImages = {};
  final Map<String, Uint8List> _inMemoryLayers = {};
  int _artworkSaveSeq = 0;

  final Set<String> _completedChallengeDays = {};
  int _streakCount = 0;
  String? _lastChallengeDate;

  final Set<String> _joinedEvents = {};
  final Map<String, Set<int>> _eventMilestones = {};
  final Set<String> _purchasedPageIds = {};
  final Set<String> _coloredPageIds = {};
  final Set<String> _purchasedFeatureIds = {};
  final Map<String, DateTime> _featureExpiries = {};
  final Set<String> _bookmarkedPageIds = {};
  final Set<String> _favoriteTemplateIds = {};
  final Set<String> _purchasedStoryPackIds = {};

  bool get isInitialized => _initialized;
  bool get rememberMe => _rememberMe;
  bool get shouldShowPlansAfterAuth => _shouldShowPlansAfterAuth;
  bool get isSignedIn => _currentUser != null;
  bool get isGuestUser => _currentUser?.isGuest ?? true;
  bool get canMakePurchases => _currentUser != null && !_currentUser!.isGuest;
  UserAccount? get currentUser => _currentUser;
  AppSettings get settings => _settings;
  List<GalleryArtwork> get gallery => List.unmodifiable(_gallery);
  int get streakCount => _streakCount;
  Set<String> get joinedEvents => Set.unmodifiable(_joinedEvents);
  Set<String> get purchasedPageIds => Set.unmodifiable(_purchasedPageIds);
  Set<String> get coloredPageIds => Set.unmodifiable(_coloredPageIds);
  Set<String> get purchasedFeatureIds => Set.unmodifiable(_purchasedFeatureIds);
  Set<String> get bookmarkedPageIds => Set.unmodifiable(_bookmarkedPageIds);
  Set<String> get favoriteTemplateIds => Set.unmodifiable(_favoriteTemplateIds);
  Set<String> get purchasedStoryPackIds =>
      canMakePurchases ? Set.unmodifiable(_purchasedStoryPackIds) : const {};
  bool get hasMonthlySubscription =>
      isLifetimeProAccount || (canMakePurchases && _settings.isProUnlocked);
  bool get isLifetimeProAccount =>
      canMakePurchases && (_currentUser?.hasLifetimePro ?? false);
  bool get autoRenewSubscription => _settings.autoRenewSubscription;

  bool isPageColoredByUser(String pageId) => _coloredPageIds.contains(pageId);

  bool isStoryPackPurchased(String storyId) =>
      isLifetimeProAccount ||
      (canMakePurchases && _purchasedStoryPackIds.contains(storyId));

  List<StoryBookDef> get ownedStoryPacks => StoriesData.all
      .where((b) => isStoryPackPurchased(b.id))
      .toList(growable: false);

  bool _isMonthlyFeatureActive(String key) {
    if (!canMakePurchases) return false;
    final exp = _featureExpiries[key];
    if (exp != null) {
      return exp.isAfter(DateTime.now());
    }
    return _purchasedFeatureIds.contains(key);
  }

  bool isPagePurchased(ColoringPageDef page) {
    if (isLifetimeProAccount) return true;
    if (page.isStoryScene) {
      final chapter = StoriesData.chapterForPageId(page.id);
      if (chapter == null) return false;
      return isStoryPackPurchased(chapter.storyId);
    }
    return !page.isPro ||
        (canMakePurchases &&
            (_settings.isProUnlocked ||
                _purchasedPageIds.contains(page.id) ||
                _coloredPageIds.contains(page.id)));
  }

  bool isBrushUnlocked(BrushTool tool) =>
      !tool.isPro ||
      isLifetimeProAccount ||
      (canMakePurchases &&
          (_settings.isProUnlocked ||
              _isMonthlyFeatureActive(tool.purchaseKey)));

  bool isFeatureUnlocked(StudioFeature feature) =>
      isLifetimeProAccount ||
      (canMakePurchases &&
          (_settings.isProUnlocked ||
              _isMonthlyFeatureActive(feature.storageKey)));

  bool isPaperTextureUnlocked(PaperTextureKind kind) =>
      kind == PaperTextureKind.smooth ||
      kind == PaperTextureKind.coldPress ||
      isFeatureUnlocked(StudioFeature.textures);

  bool isSwatchUnlocked(AppSwatch swatch) => switch (swatch.kind) {
        SwatchKind.solid => true,
        SwatchKind.gradient => isFeatureUnlocked(StudioFeature.gradient),
        SwatchKind.texture => isFeatureUnlocked(StudioFeature.textures),
      };

  bool isPageExplicitlyPurchased(String pageId) =>
      _purchasedPageIds.contains(pageId) || _coloredPageIds.contains(pageId);

  bool isPageBookmarked(String pageId) => _bookmarkedPageIds.contains(pageId);

  bool isPageInLibrary(ColoringPageDef page) {
    if (page.isPro) {
      return isPagePurchased(page);
    }
    return _bookmarkedPageIds.contains(page.id);
  }

  static String dateKeyFor(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static String todayDateKey() => dateKeyFor(DateTime.now());

  bool isChallengeCompletedOn(DateTime date) =>
      _completedChallengeDays.contains(dateKeyFor(date));

  /// Itemized active monthly purchases (€0.25/mo tools & features, or €4.00/mo PRO).
  List<({String key, String name, double costEur, DateTime? expiresAt})>
      get activeMonthlyPurchases {
    final items =
        <({String key, String name, double costEur, DateTime? expiresAt})>[];
    if (_settings.isProUnlocked) {
      if (canMakePurchases) {
        items.add((
          key: 'pro_monthly',
          name: 'BrushHaven PRO Monthly',
          costEur: 4.00,
          expiresAt: _settings.subscriptionExpiresAtIso == null
              ? null
              : DateTime.tryParse(_settings.subscriptionExpiresAtIso!),
        ));
      }
    }
    for (final feat in StudioFeature.values) {
      if (_isMonthlyFeatureActive(feat.storageKey)) {
        items.add((
          key: feat.storageKey,
          name: feat.label,
          costEur: 0.25,
          expiresAt: _featureExpiries[feat.storageKey],
        ));
      }
    }
    for (final tool in BrushTool.values) {
      if (tool.isPro && _isMonthlyFeatureActive(tool.purchaseKey)) {
        items.add((
          key: tool.purchaseKey,
          name: '${tool.label} Brush',
          costEur: 0.25,
          expiresAt: _featureExpiries[tool.purchaseKey],
        ));
      }
    }
    return items;
  }

  double get activeMonthlyTotalEur =>
      activeMonthlyPurchases.fold(0.0, (sum, item) => sum + item.costEur);

  List<ColoringPageDef> get permanentlyUnlockedPaidPages => ColoringPages.all
      .where(
        (p) =>
            p.isPro &&
            !p.isStoryScene &&
            (_purchasedPageIds.contains(p.id) || _coloredPageIds.contains(p.id)),
      )
      .toList(growable: false);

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

  static String _storagePrefixFor(UserAccount user) {
    final safeId = user.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return 'u_${safeId}_';
  }

  String? _scopedKey(String baseKey, [UserAccount? userOverride]) {
    final user = userOverride ?? _currentUser;
    if (user == null) return null;
    return '${_storagePrefixFor(user)}$baseKey';
  }

  Future<String?> _getUserString(
    String baseKey, [
    UserAccount? userOverride,
  ]) async {
    final key = _scopedKey(baseKey, userOverride);
    if (key == null) return null;
    return _getString(key);
  }

  Future<void> _setUserString(
    String baseKey,
    String value, [
    UserAccount? userOverride,
  ]) async {
    final key = _scopedKey(baseKey, userOverride);
    if (key == null) return;
    await _setString(key, value);
  }

  Future<void> _removeUserKey(
    String baseKey, [
    UserAccount? userOverride,
  ]) async {
    final key = _scopedKey(baseKey, userOverride);
    if (key == null) return;
    await _removeKey(key);
  }

  AppStateController() {
    _ensurePresetProAccounts();
  }

  Future<void> init() async {
    if (_initialized) return;

    // Fast parallel boot read so splash loader & AppTheme apply saved theme/language
    // within milliseconds before sequential account/gallery hydration completes.
    try {
      final early = await Future.wait([
        _getString(_kAppLanguageKey),
        _getString(_kSurfaceThemeKey),
        _getString(_kRememberMeKey),
        _getString(_kCurrentUserKey),
      ]);
      final earlyLang = (early[0] != null && early[0]!.isNotEmpty)
          ? AppLanguage.fromCode(early[0])
          : _settings.language;
      var bootSurface = _parseSurfaceTheme(early[1]);
      final remember = early[2] != 'false';
      if (remember && early[3] != null) {
        try {
          final earlyUser = UserAccount.fromJson(
            jsonDecode(early[3]!) as Map<String, dynamic>,
          );
          if (!earlyUser.isGuest) {
            final uSettingsRaw = await _getUserString(_kSettingsKey, earlyUser);
            if (uSettingsRaw != null) {
              final decoded =
                  jsonDecode(uSettingsRaw) as Map<String, dynamic>;
              final rawSurface = decoded['surfaceTheme'];
              if (rawSurface is int) {
                bootSurface = SurfaceTheme.values[
                    rawSurface.clamp(0, SurfaceTheme.values.length - 1)];
              } else if (rawSurface is String) {
                bootSurface = _parseSurfaceTheme(rawSurface);
              }
            }
          }
        } catch (_) {}
      }
      _settings = _settings.copyWith(
        language: earlyLang,
        surfaceTheme: bootSurface,
      );
      AppStrings.setLanguage(earlyLang);
      notifyListeners();
    } catch (_) {}

    if (!kIsWeb) {
      try {
        _filesDirPath = await _channel.invokeMethod<String>('getFilesDir');
      } catch (_) {}
    }
    try {
      await _loadFromStorage();
      await processBillingCycleCheck();
    } catch (_) {
      // Allows widget tests without platform channels to still run cleanly.
    }
    _ensurePresetProAccounts();
    _initialized = true;
    notifyListeners();
  }

  static final List<UserAccount> _presetLifetimeProAccounts = [
    UserAccount(
      id: 'vip_dorra',
      name: 'Dorra',
      email: 'dorra@vip.brushhaven.app',
      password: 'Dorra123*',
      bio: 'Lifetime PRO VIP • All packs & drops unlocked forever.',
      avatarColorValue: UserAccount.avatarColors[0].toARGB32(),
      avatarIconIndex: 0,
      isGuest: false,
      joinedAtIso: '2026-01-01T00:00:00.000',
      hasLifetimePro: true,
    ),
    UserAccount(
      id: 'vip_maram',
      name: 'Maram',
      email: 'maram@vip.brushhaven.app',
      password: 'Maram123*',
      bio: 'Lifetime PRO VIP • All packs & drops unlocked forever.',
      avatarColorValue: UserAccount.avatarColors[1].toARGB32(),
      avatarIconIndex: 2,
      isGuest: false,
      joinedAtIso: '2026-01-01T00:00:00.000',
      hasLifetimePro: true,
    ),
    UserAccount(
      id: 'vip_youssef',
      name: 'Youssef',
      email: 'youssef@vip.brushhaven.app',
      password: 'Youssef123*',
      bio: 'Lifetime PRO VIP • All packs & drops unlocked forever.',
      avatarColorValue: UserAccount.avatarColors[2].toARGB32(),
      avatarIconIndex: 1,
      isGuest: false,
      joinedAtIso: '2026-01-01T00:00:00.000',
      hasLifetimePro: true,
    ),
  ];

  void _ensurePresetProAccounts() {
    for (final preset in _presetLifetimeProAccounts) {
      final existing = _registeredAccounts[preset.email];
      if (existing == null) {
        _registeredAccounts[preset.email] = preset;
      } else if (!existing.hasLifetimePro) {
        _registeredAccounts[preset.email] =
            existing.copyWith(hasLifetimePro: true);
      }
      if (_currentUser != null &&
          _currentUser!.email == preset.email &&
          !_currentUser!.hasLifetimePro) {
        _currentUser = _currentUser!.copyWith(hasLifetimePro: true);
      }
    }
  }

  void consumePlansAfterAuth() {
    _shouldShowPlansAfterAuth = false;
  }

  static SurfaceTheme _parseSurfaceTheme(String? raw) {
    if (raw != null && raw.isNotEmpty) {
      for (final theme in SurfaceTheme.values) {
        if (theme.name == raw) return theme;
      }
    }
    return SurfaceTheme.obsidianPro;
  }

  void _clearInMemoryUserState() {
    _gallery.clear();
    _inMemoryImages.clear();
    _inMemoryLayers.clear();
    _completedChallengeDays.clear();
    _streakCount = 0;
    _lastChallengeDate = null;
    _joinedEvents.clear();
    _eventMilestones.clear();
    _purchasedPageIds.clear();
    _coloredPageIds.clear();
    _purchasedFeatureIds.clear();
    _featureExpiries.clear();
    _bookmarkedPageIds.clear();
    _favoriteTemplateIds.clear();
    _purchasedStoryPackIds.clear();
    _settings = AppSettings(
      language: _settings.language,
      surfaceTheme: _settings.surfaceTheme,
    );
  }

  /// Moves any legacy un-scoped user data into Dorra's isolated storage namespace once
  /// so other accounts never inherit Dorra's works, streaks, bookmarks, or purchases.
  Future<void> _migrateLegacyGlobalStateIfNeeded() async {
    final migrated = await _getString(_kUserScopingMigratedKey);
    if (migrated == 'true') return;
    final dorra = _presetLifetimeProAccounts.first;
    for (final key in _userScopedKeys) {
      final legacyVal = await _getString(key);
      if (legacyVal != null) {
        final dorraKey = '${_storagePrefixFor(dorra)}$key';
        final existingDorra = await _getString(dorraKey);
        if (existingDorra == null) {
          await _setString(dorraKey, legacyVal);
        }
        await _removeKey(key);
      }
    }
    await _setString(_kUserScopingMigratedKey, 'true');
  }

  Future<void> _loadFromStorage() async {
    final rememberRaw = await _getString(_kRememberMeKey);
    _rememberMe = rememberRaw != 'false';

    final accountsRaw = await _getString(_kAccountsMapKey);
    if (accountsRaw != null) {
      final decoded = jsonDecode(accountsRaw) as Map<String, dynamic>;
      decoded.forEach((email, val) {
        _registeredAccounts[email] =
            UserAccount.fromJson(val as Map<String, dynamic>);
      });
    }

    await _migrateLegacyGlobalStateIfNeeded();

    final savedLangCode = await _getString(_kAppLanguageKey);
    final savedSurfaceRaw = await _getString(_kSurfaceThemeKey);
    _settings = _settings.copyWith(
      language: (savedLangCode != null && savedLangCode.isNotEmpty)
          ? AppLanguage.fromCode(savedLangCode)
          : _settings.language,
      surfaceTheme: _parseSurfaceTheme(savedSurfaceRaw),
    );
    AppStrings.setLanguage(_settings.language);

    final userRaw = await _getString(_kCurrentUserKey);
    if (userRaw != null) {
      final loaded = UserAccount.fromJson(
        jsonDecode(userRaw) as Map<String, dynamic>,
      );
      if (_rememberMe && !loaded.isGuest) {
        _currentUser = loaded;
      } else {
        _currentUser = null;
      }
    }

    await _loadUserScopedState(_currentUser);
  }

  Future<void> _loadUserScopedState(UserAccount? user) async {
    _clearInMemoryUserState();
    final savedLangCode = await _getString(_kAppLanguageKey);
    final savedSurfaceRaw = await _getString(_kSurfaceThemeKey);
    var effectiveSurface = _parseSurfaceTheme(savedSurfaceRaw);
    _settings = _settings.copyWith(
      language: (savedLangCode != null && savedLangCode.isNotEmpty)
          ? AppLanguage.fromCode(savedLangCode)
          : _settings.language,
      surfaceTheme: effectiveSurface,
    );
    AppStrings.setLanguage(_settings.language);

    if (user == null) return;

    final settingsRaw = await _getUserString(_kSettingsKey, user);
    if (settingsRaw != null) {
      final decodedSettings = jsonDecode(settingsRaw) as Map<String, dynamic>;
      _settings = AppSettings.fromJson(decodedSettings);
      if (decodedSettings.containsKey('surfaceTheme')) {
        effectiveSurface = _settings.surfaceTheme;
        if (savedSurfaceRaw != effectiveSurface.name) {
          await _setString(_kSurfaceThemeKey, effectiveSurface.name);
        }
      }
    }
    _settings = _settings.copyWith(
      language: (savedLangCode != null && savedLangCode.isNotEmpty)
          ? AppLanguage.fromCode(savedLangCode)
          : _settings.language,
      surfaceTheme: effectiveSurface,
    );
    if (user.isGuest && _settings.isProUnlocked) {
      _settings = _settings.copyWith(
        isProUnlocked: false,
        clearSubscriptionExpiry: true,
      );
    }
    AppStrings.setLanguage(_settings.language);

    final galleryRaw = await _getUserString(_kGalleryKey, user);
    if (galleryRaw != null) {
      final list = jsonDecode(galleryRaw) as List<dynamic>;
      for (final raw in list) {
        final art = GalleryArtwork.fromJson(raw as Map<String, dynamic>);
        final resolvedIdx = ColoringPages.resolvePageIndex(
          pageId: art.pageId,
          pageTitle: art.pageTitle,
          fallbackIndex: art.pageIndex,
        );
        final resolvedId = ColoringPages.all[resolvedIdx].id;
        _gallery.add(
          (resolvedIdx != art.pageIndex || art.pageId != resolvedId)
              ? art.copyWith(pageIndex: resolvedIdx, pageId: resolvedId)
              : art,
        );
      }
      if (kIsWeb) {
        for (final art in _gallery) {
          final b64 = await _getString('cs_img_${art.id}');
          if (b64 != null && b64.isNotEmpty) {
            try {
              _inMemoryImages[art.id] = base64Decode(b64);
            } catch (_) {}
          }
          final layerB64 = await _getString('cs_layer_${art.id}');
          if (layerB64 != null && layerB64.isNotEmpty) {
            try {
              _inMemoryLayers[art.id] = base64Decode(layerB64);
            } catch (_) {}
          }
        }
      }
    }

    final completedRaw = await _getUserString(_kCompletedChallengesKey, user);
    if (completedRaw != null) {
      final list = (jsonDecode(completedRaw) as List<dynamic>).cast<String>();
      _completedChallengeDays.addAll(list);
    }

    final streakRaw = await _getUserString(_kStreakCountKey, user);
    _streakCount = int.tryParse(streakRaw ?? '') ?? 0;
    _lastChallengeDate = await _getUserString(_kLastChallengeDateKey, user);

    final joinedRaw = await _getUserString(_kJoinedEventsKey, user);
    if (joinedRaw != null) {
      final list = (jsonDecode(joinedRaw) as List<dynamic>).cast<String>();
      _joinedEvents.addAll(list);
    }

    final milestoneRaw = await _getUserString(_kEventMilestonesKey, user);
    if (milestoneRaw != null) {
      final map = jsonDecode(milestoneRaw) as Map<String, dynamic>;
      map.forEach((k, v) {
        _eventMilestones[k] = (v as List<dynamic>).cast<int>().toSet();
      });
    }

    final purchasedRaw = await _getUserString(_kPurchasedPagesKey, user);
    if (purchasedRaw != null) {
      final list = (jsonDecode(purchasedRaw) as List<dynamic>).cast<String>();
      _purchasedPageIds.addAll(list);
    }

    final coloredRaw = await _getUserString(_kColoredPagesKey, user);
    if (coloredRaw != null) {
      final list = (jsonDecode(coloredRaw) as List<dynamic>).cast<String>();
      _coloredPageIds.addAll(list);
    }

    final purchasedFeatRaw =
        await _getUserString(_kPurchasedFeaturesKey, user);
    if (purchasedFeatRaw != null) {
      final list =
          (jsonDecode(purchasedFeatRaw) as List<dynamic>).cast<String>();
      _purchasedFeatureIds.addAll(list);
    }

    final expiriesRaw = await _getUserString(_kFeatureExpiriesKey, user);
    if (expiriesRaw != null) {
      final map = jsonDecode(expiriesRaw) as Map<String, dynamic>;
      map.forEach((k, v) {
        final dt = DateTime.tryParse(v.toString());
        if (dt != null) _featureExpiries[k] = dt;
      });
    } else if (_purchasedFeatureIds.isNotEmpty) {
      final fallbackExp = DateTime.now().add(const Duration(days: 30));
      for (final id in _purchasedFeatureIds) {
        _featureExpiries[id] = fallbackExp;
      }
    }

    final bookmarkedRaw = await _getUserString(_kBookmarkedPagesKey, user);
    if (bookmarkedRaw != null) {
      final list = (jsonDecode(bookmarkedRaw) as List<dynamic>).cast<String>();
      _bookmarkedPageIds.addAll(list);
    }

    final favTemplatesRaw =
        await _getUserString(_kFavoriteTemplatesKey, user);
    if (favTemplatesRaw != null) {
      final list =
          (jsonDecode(favTemplatesRaw) as List<dynamic>).cast<String>();
      _favoriteTemplateIds.addAll(list);
    }

    final storyPacksRaw =
        await _getUserString(_kPurchasedStoryPacksKey, user);
    if (storyPacksRaw != null) {
      final list = (jsonDecode(storyPacksRaw) as List<dynamic>).cast<String>();
      _purchasedStoryPackIds.addAll(list);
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
      return AppStrings.current.errNameShort;
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return AppStrings.current.errInvalidEmail;
    }
    if (password.length < 4) {
      return AppStrings.current.errPasswordShort;
    }
    if (_registeredAccounts.containsKey(cleanEmail)) {
      return AppStrings.current.errEmailExists;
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
    _rememberMe = true;
    await _loadUserScopedState(account);
    _shouldShowPlansAfterAuth = !hasMonthlySubscription;
    await _setString(_kRememberMeKey, 'true');
    await _saveUserPrefs();
    notifyListeners();
    return null;
  }

  Future<String?> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    _ensurePresetProAccounts();
    final query = email.trim().toLowerCase();
    if (query.isEmpty || password.isEmpty) {
      return AppStrings.current.errEmptyFields;
    }
    UserAccount? existing = _registeredAccounts[query];
    if (existing == null) {
      final matches = _registeredAccounts.values
          .where(
            (acc) =>
                !acc.isGuest &&
                (acc.name.trim().toLowerCase() == query ||
                    acc.email.split('@').first.toLowerCase() == query),
          )
          .toList()
        ..sort((a, b) {
          // Prefer Lifetime VIP accounts or exact password matches first.
          final aVip = a.hasLifetimePro ? 0 : 1;
          final bVip = b.hasLifetimePro ? 0 : 1;
          if (aVip != bVip) return aVip.compareTo(bVip);
          final aPass = a.password == password ? 0 : 1;
          final bPass = b.password == password ? 0 : 1;
          return aPass.compareTo(bPass);
        });
      if (matches.isNotEmpty) {
        existing = matches.first;
      }
    }
    if (existing == null) {
      return '${AppStrings.current.errNoAccountFoundPrefix}$query.';
    }
    if (existing.password != password) {
      return AppStrings.current.errWrongPassword;
    }
    _currentUser = existing;
    _rememberMe = rememberMe;
    await _loadUserScopedState(existing);
    await processBillingCycleCheck();
    _shouldShowPlansAfterAuth = !hasMonthlySubscription;
    await _setString(_kRememberMeKey, rememberMe ? 'true' : 'false');
    await _saveUserPrefs();
    notifyListeners();
    return null;
  }

  Future<void> continueAsGuest() async {
    _shouldShowPlansAfterAuth = false;
    final guest = UserAccount(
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
    _currentUser = guest;
    await _loadUserScopedState(guest);
    if (_settings.isProUnlocked) {
      _settings = _settings.copyWith(
        isProUnlocked: false,
        clearSubscriptionExpiry: true,
      );
      await _setUserString(_kSettingsKey, jsonEncode(_settings.toJson()));
    }
    await _saveUserPrefs();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required int avatarColorValue,
    required int avatarIconIndex,
    String? newPassword,
  }) async {
    final current = _currentUser;
    if (current == null) return;
    final cleanPassword =
        (newPassword != null && newPassword.trim().length >= 4)
            ? newPassword.trim()
            : current.password;
    final updated = current.copyWith(
      name: name.trim().isEmpty ? current.name : name.trim(),
      bio: bio.trim(),
      avatarColorValue: avatarColorValue,
      avatarIconIndex: avatarIconIndex,
      password: cleanPassword,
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
    _shouldShowPlansAfterAuth = false;
    _clearInMemoryUserState();
    await _saveUserPrefs();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // SETTINGS
  // ---------------------------------------------------------------------------

  Future<void> updateSettings(AppSettings next) async {
    final sanitized = (!canMakePurchases && next.isProUnlocked)
        ? next.copyWith(isProUnlocked: false, clearSubscriptionExpiry: true)
        : next;
    _settings = sanitized;
    AppStrings.setLanguage(sanitized.language);
    await _setString(_kAppLanguageKey, sanitized.language.code);
    await _setString(_kSurfaceThemeKey, sanitized.surfaceTheme.name);
    await _setUserString(_kSettingsKey, jsonEncode(sanitized.toJson()));
    notifyListeners();
  }

  Future<void> setAppLanguage(AppLanguage language) async {
    _settings = _settings.copyWith(language: language);
    AppStrings.setLanguage(language);
    await _setString(_kAppLanguageKey, language.code);
    await _setUserString(_kSettingsKey, jsonEncode(_settings.toJson()));
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // GALLERY
  // ---------------------------------------------------------------------------

  Uint8List? getInMemoryArtworkBytes(String id) => _inMemoryImages[id];

  Future<Uint8List?> loadArtworkCompositeBytes(GalleryArtwork item) async {
    return _inMemoryImages[item.id] ??
        await readSavedArtworkFileBytes(item.imagePath);
  }

  Future<Uint8List?> loadArtworkLayerBytes(GalleryArtwork item) async {
    final mem = _inMemoryLayers[item.id];
    if (mem != null) return mem;
    if (item.layerPath.isNotEmpty) {
      final disk = await readSavedArtworkFileBytes(item.layerPath);
      if (disk != null) {
        _inMemoryLayers[item.id] = disk;
        return disk;
      }
    }
    return null;
  }

  Future<GalleryArtwork> saveArtworkToGallery({
    required Uint8List pngBytes,
    required int pageIndex,
    required String pageTitle,
    String sourceTag = 'studio',
    EditableCanvasSnapshot? snapshot,
  }) async {
    final id = 'art_${DateTime.now().millisecondsSinceEpoch}_${++_artworkSaveSeq}';
    String savedPath = '';
    String savedLayerPath = '';
    if (!kIsWeb && _filesDirPath != null && _filesDirPath!.isNotEmpty) {
      savedPath = await saveGalleryImageFile(
        filesDirPath: _filesDirPath!,
        id: id,
        pngBytes: pngBytes,
      );
      if (snapshot?.paintLayerBytes != null) {
        savedLayerPath = await saveGalleryImageFile(
          filesDirPath: _filesDirPath!,
          id: '${id}_layer',
          pngBytes: snapshot!.paintLayerBytes!,
        );
      }
    }
    _inMemoryImages[id] = pngBytes;
    if (snapshot?.paintLayerBytes != null) {
      _inMemoryLayers[id] = snapshot!.paintLayerBytes!;
    }
    if (kIsWeb) {
      await _setString('cs_img_$id', base64Encode(pngBytes));
      if (snapshot?.paintLayerBytes != null) {
        await _setString(
          'cs_layer_$id',
          base64Encode(snapshot!.paintLayerBytes!),
        );
      }
    }

    final isColored = snapshot == null
        ? true
        : (snapshot.paintLayerBytes != null || snapshot.stickers.isNotEmpty);

    final safeIdx = ColoringPages.resolvePageIndex(
      pageTitle: pageTitle,
      fallbackIndex: pageIndex,
    );
    final resolvedPageId = ColoringPages.all[safeIdx].id;

    final artwork = GalleryArtwork(
      id: id,
      pageIndex: safeIdx,
      pageId: resolvedPageId,
      pageTitle: pageTitle,
      imagePath: savedPath,
      createdAtIso: DateTime.now().toIso8601String(),
      isFavorite: false,
      sourceTag: sourceTag,
      isColored: isColored,
      layerPath: savedLayerPath,
      paperColorValue: snapshot?.paperColorValue,
      paperTextureIndex: snapshot?.paperTextureIndex,
      finishingEffectIndex: snapshot?.finishingEffectIndex,
      effectIntensity: snapshot?.effectIntensity,
      canvasPresetIndex: snapshot?.canvasPresetIndex,
      stickersJson: snapshot?.stickers ?? const <Map<String, dynamic>>[],
    );
    _gallery.insert(0, artwork);
    await _persistGallery();
    if (pageIndex >= 0 && pageIndex < ColoringPages.all.length) {
      await markPageColored(ColoringPages.all[pageIndex].id);
    } else {
      notifyListeners();
    }
    return artwork;
  }

  bool isTemplateFavorited(String pageId) =>
      _favoriteTemplateIds.contains(pageId);

  Future<void> toggleFavoriteTemplate(String pageId) async {
    if (_favoriteTemplateIds.contains(pageId)) {
      _favoriteTemplateIds.remove(pageId);
    } else {
      _favoriteTemplateIds.add(pageId);
    }
    await _setUserString(
      _kFavoriteTemplatesKey,
      jsonEncode(_favoriteTemplateIds.toList()),
    );
    notifyListeners();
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
    _inMemoryLayers.remove(id);
    if (kIsWeb) {
      await _removeKey('cs_img_$id');
      await _removeKey('cs_layer_$id');
    } else {
      if (removed.imagePath.isNotEmpty) {
        await deleteGalleryImageFile(removed.imagePath);
      }
      if (removed.layerPath.isNotEmpty) {
        await deleteGalleryImageFile(removed.layerPath);
      }
    }
    await _persistGallery();
    notifyListeners();
  }

  Future<void> _persistGallery() async {
    final encoded = jsonEncode(_gallery.map((a) => a.toJson()).toList());
    await _setUserString(_kGalleryKey, encoded);
  }

  Future<void> markPageColored(String pageId) async {
    if (_coloredPageIds.contains(pageId)) return;
    _coloredPageIds.add(pageId);
    await _setUserString(
      _kColoredPagesKey,
      jsonEncode(_coloredPageIds.toList()),
    );
    notifyListeners();
  }

  Future<bool> purchasePage(String pageId) async {
    if (!canMakePurchases) return false;
    if (_purchasedPageIds.contains(pageId)) return true;
    _purchasedPageIds.add(pageId);
    await _setUserString(
      _kPurchasedPagesKey,
      jsonEncode(_purchasedPageIds.toList()),
    );
    notifyListeners();
    return true;
  }

  Future<bool> purchaseStoryPacks(Iterable<String> storyIds) async {
    if (!canMakePurchases) return false;
    final ids = storyIds.where((id) => StoriesData.bookForId(id) != null).toSet();
    if (ids.isEmpty) return false;
    _purchasedStoryPackIds.addAll(ids);
    await _setUserString(
      _kPurchasedStoryPacksKey,
      jsonEncode(_purchasedStoryPackIds.toList()),
    );
    notifyListeners();
    return true;
  }

  Future<bool> _grantMonthlyToolOrFeature(
    String key, {
    DateTime? expiresAt,
  }) async {
    if (!canMakePurchases) return false;
    _purchasedFeatureIds.add(key);
    _featureExpiries[key] =
        expiresAt ?? DateTime.now().add(const Duration(days: 30));
    await _persistMonthlyTools();
    notifyListeners();
    return true;
  }

  Future<void> _persistMonthlyTools() async {
    await _setUserString(
      _kPurchasedFeaturesKey,
      jsonEncode(_purchasedFeatureIds.toList()),
    );
    final expMap = <String, String>{};
    _featureExpiries.forEach((k, v) => expMap[k] = v.toIso8601String());
    await _setUserString(_kFeatureExpiriesKey, jsonEncode(expMap));
  }

  Future<bool> purchaseBrush(BrushTool tool, {DateTime? expiresAt}) =>
      _grantMonthlyToolOrFeature(tool.purchaseKey, expiresAt: expiresAt);

  Future<bool> purchaseStudioFeature(
    StudioFeature feature, {
    DateTime? expiresAt,
  }) =>
      _grantMonthlyToolOrFeature(feature.storageKey, expiresAt: expiresAt);

  Future<void> setAutoRenewSubscription(bool enabled) async {
    await updateSettings(_settings.copyWith(autoRenewSubscription: enabled));
  }

  Future<bool> activateMonthlySubscription({
    bool? autoRenew,
    DateTime? expiresAt,
  }) async {
    if (!canMakePurchases) return false;
    final exp = expiresAt ?? DateTime.now().add(const Duration(days: 30));
    await updateSettings(
      _settings.copyWith(
        isProUnlocked: true,
        autoRenewSubscription: autoRenew ?? _settings.autoRenewSubscription,
        subscriptionExpiresAtIso: exp.toIso8601String(),
      ),
    );
    return true;
  }

  /// Processes end-of-month billing checks:
  /// - Single monthly tools/brushes expire at cycle end and reset to be purchased again.
  /// - Monthly PRO renews if Auto-Renew is ON; if Auto-Renew is OFF and expired, PRO ends
  ///   while any pic/sticker/card/story colored by the user remains unlocked forever.
  Future<void> processBillingCycleCheck({DateTime? now}) async {
    final current = now ?? DateTime.now();
    bool changed = false;

    final expiredKeys = _featureExpiries.entries
        .where((e) => !e.value.isAfter(current))
        .map((e) => e.key)
        .toList();
    if (expiredKeys.isNotEmpty) {
      for (final k in expiredKeys) {
        _featureExpiries.remove(k);
        _purchasedFeatureIds.remove(k);
      }
      await _persistMonthlyTools();
      changed = true;
    }

    if (_settings.isProUnlocked && _settings.subscriptionExpiresAtIso != null) {
      final subExp = DateTime.tryParse(_settings.subscriptionExpiresAtIso!);
      if (subExp != null && !subExp.isAfter(current)) {
        if (_settings.autoRenewSubscription) {
          final nextExp = current.add(const Duration(days: 30));
          await updateSettings(
            _settings.copyWith(
              subscriptionExpiresAtIso: nextExp.toIso8601String(),
            ),
          );
          return;
        } else {
          await updateSettings(
            _settings.copyWith(
              isProUnlocked: false,
              clearSubscriptionExpiry: true,
            ),
          );
          return;
        }
      }
    }

    if (changed) notifyListeners();
  }

  Future<void> toggleBookmarkPage(String pageId) async {
    if (_bookmarkedPageIds.contains(pageId)) {
      _bookmarkedPageIds.remove(pageId);
    } else {
      _bookmarkedPageIds.add(pageId);
    }
    await _setUserString(
      _kBookmarkedPagesKey,
      jsonEncode(_bookmarkedPageIds.toList()),
    );
    notifyListeners();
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

    await _setUserString(
        _kCompletedChallengesKey, jsonEncode(_completedChallengeDays.toList()));
    await _setUserString(_kStreakCountKey, '$_streakCount');
    await _setUserString(_kLastChallengeDateKey, today);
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
    await _setUserString(
      _kJoinedEventsKey,
      jsonEncode(_joinedEvents.toList()),
    );
    final map = <String, dynamic>{};
    _eventMilestones.forEach((k, v) => map[k] = v.toList());
    await _setUserString(_kEventMilestonesKey, jsonEncode(map));
  }

  Future<void> resetAllProgress() async {
    for (final art in _gallery) {
      if (kIsWeb) {
        await _removeKey('cs_img_${art.id}');
      } else if (art.imagePath.isNotEmpty) {
        await deleteGalleryImageFile(art.imagePath);
      }
    }
    _clearInMemoryUserState();
    AppStrings.setLanguage(_settings.language);

    for (final key in _userScopedKeys) {
      await _removeUserKey(key);
    }
    _ensurePresetProAccounts();
    notifyListeners();
  }
}
