import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../theme/art_desk_theme.dart';
import 'coloring_models.dart';

enum PaperTone {
  pureWhite('Pure White', Color(0xFFFFFFFF)),
  warmCream('Warm Cream', Color(0xFFFFFBF2)),
  softIvory('Soft Ivory', Color(0xFFF6F2E9));

  const PaperTone(this.label, this.color);
  final String label;
  final Color color;
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.bio,
    required this.avatarColorValue,
    required this.avatarIconIndex,
    required this.isGuest,
    required this.joinedAtIso,
    this.hasLifetimePro = false,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final String bio;
  final int avatarColorValue;
  final int avatarIconIndex;
  final bool isGuest;
  final String joinedAtIso;
  final bool hasLifetimePro;

  static const List<Color> avatarColors = [
    Color(0xFF2563EB),
    Color(0xFFD9386A),
    Color(0xFF0D9488),
    Color(0xFFD97706),
    Color(0xFF7C3AED),
    Color(0xFF059669),
  ];

  static const List<IconData> avatarIcons = [
    Icons.palette_rounded,
    Icons.brush_rounded,
    Icons.auto_awesome_rounded,
    Icons.face_3_rounded,
    Icons.local_florist_rounded,
    Icons.star_rounded,
  ];

  Color get avatarColor => Color(avatarColorValue);
  IconData get avatarIcon =>
      avatarIcons[avatarIconIndex.clamp(0, avatarIcons.length - 1)];

  UserAccount copyWith({
    String? name,
    String? email,
    String? password,
    String? bio,
    int? avatarColorValue,
    int? avatarIconIndex,
    bool? isGuest,
    bool? hasLifetimePro,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      bio: bio ?? this.bio,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      avatarIconIndex: avatarIconIndex ?? this.avatarIconIndex,
      isGuest: isGuest ?? this.isGuest,
      joinedAtIso: joinedAtIso,
      hasLifetimePro: hasLifetimePro ?? this.hasLifetimePro,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'bio': bio,
        'avatarColorValue': avatarColorValue,
        'avatarIconIndex': avatarIconIndex,
        'isGuest': isGuest,
        'joinedAtIso': joinedAtIso,
        'hasLifetimePro': hasLifetimePro,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String? ?? 'user_1',
        name: json['name'] as String? ?? 'Artist',
        email: json['email'] as String? ?? '',
        password: json['password'] as String? ?? '',
        bio: json['bio'] as String? ?? 'Coloring every day for calm & joy.',
        avatarColorValue:
            json['avatarColorValue'] as int? ?? const Color(0xFF2563EB).toARGB32(),
        avatarIconIndex: json['avatarIconIndex'] as int? ?? 0,
        isGuest: json['isGuest'] as bool? ?? false,
        joinedAtIso: json['joinedAtIso'] as String? ?? DateTime.now().toIso8601String(),
        hasLifetimePro: json['hasLifetimePro'] as bool? ?? false,
      );
}

class AppSettings {
  const AppSettings({
    this.defaultBrushSize = 22.0,
    this.defaultOpacity = 1.0,
    this.paperTone = PaperTone.pureWhite,
    this.paperTexture = PaperTextureKind.coldPress,
    this.hapticFeedback = true,
    this.confirmClear = true,
    this.dailyReminders = true,
    this.gestureShortcuts = true,
    this.slidersOnRight = false,
    this.favoriteTools = defaultFavoriteTools,
    this.accentColorIndex = 0,
    this.surfaceTheme = SurfaceTheme.obsidianPro,
    this.workspaceMode = WorkspaceMode.studio,
    this.isProUnlocked = false,
    this.autoRenewSubscription = true,
    this.subscriptionExpiresAtIso,
    this.language = AppLanguage.english,
  });

  static const List<String> defaultFavoriteTools = [
    'fillBucket',
    'waxCrayon',
    'softPastel',
    'wetWash',
    'softRound',
    'smudgeFinger',
  ];

  final double defaultBrushSize;
  final double defaultOpacity;
  final PaperTone paperTone;
  final PaperTextureKind paperTexture;
  final bool hapticFeedback;
  final bool confirmClear;
  final bool dailyReminders;
  final bool gestureShortcuts;
  final bool slidersOnRight;
  final List<String> favoriteTools;
  final int accentColorIndex;
  final SurfaceTheme surfaceTheme;
  final WorkspaceMode workspaceMode;
  final bool isProUnlocked;
  final bool autoRenewSubscription;
  final String? subscriptionExpiresAtIso;
  final AppLanguage language;

  static const List<(String, Color)> accentOptions = [
    ('Studio Blue', Color(0xFF2563EB)),
    ('Berry Rose', Color(0xFFD9386A)),
    ('Emerald Mint', Color(0xFF0D9488)),
    ('Sunset Amber', Color(0xFFD97706)),
  ];

  bool get isDarkMode => surfaceTheme.isDark;

  AppSeason get currentSeason =>
      SeasonalAtmosphereProvider.resolveCurrentSeason();

  Color get accentColor => currentSeason.primaryAccent;

  AppThemeColors get deskColors => AppThemeColors.from(
        surfaceTheme: surfaceTheme,
        season: currentSeason,
      );

  AppSettings copyWith({
    double? defaultBrushSize,
    double? defaultOpacity,
    PaperTone? paperTone,
    PaperTextureKind? paperTexture,
    bool? hapticFeedback,
    bool? confirmClear,
    bool? dailyReminders,
    bool? gestureShortcuts,
    bool? slidersOnRight,
    List<String>? favoriteTools,
    int? accentColorIndex,
    SurfaceTheme? surfaceTheme,
    bool? isDarkMode,
    WorkspaceMode? workspaceMode,
    bool? isProUnlocked,
    bool? autoRenewSubscription,
    String? subscriptionExpiresAtIso,
    bool clearSubscriptionExpiry = false,
    AppLanguage? language,
  }) {
    final resolvedSurface = surfaceTheme ??
        (isDarkMode != null
            ? (isDarkMode ? SurfaceTheme.obsidianPro : SurfaceTheme.atelierLight)
            : this.surfaceTheme);
    return AppSettings(
      defaultBrushSize: defaultBrushSize ?? this.defaultBrushSize,
      defaultOpacity: defaultOpacity ?? this.defaultOpacity,
      paperTone: paperTone ?? this.paperTone,
      paperTexture: paperTexture ?? this.paperTexture,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      confirmClear: confirmClear ?? this.confirmClear,
      dailyReminders: dailyReminders ?? this.dailyReminders,
      gestureShortcuts: gestureShortcuts ?? this.gestureShortcuts,
      slidersOnRight: slidersOnRight ?? this.slidersOnRight,
      favoriteTools: favoriteTools ?? this.favoriteTools,
      accentColorIndex: accentColorIndex ?? this.accentColorIndex,
      surfaceTheme: resolvedSurface,
      workspaceMode: workspaceMode ?? this.workspaceMode,
      isProUnlocked: isProUnlocked ?? this.isProUnlocked,
      autoRenewSubscription:
          autoRenewSubscription ?? this.autoRenewSubscription,
      subscriptionExpiresAtIso: clearSubscriptionExpiry
          ? null
          : (subscriptionExpiresAtIso ?? this.subscriptionExpiresAtIso),
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultBrushSize': defaultBrushSize,
        'defaultOpacity': defaultOpacity,
        'paperTone': paperTone.index,
        'paperTexture': paperTexture.index,
        'hapticFeedback': hapticFeedback,
        'confirmClear': confirmClear,
        'dailyReminders': dailyReminders,
        'gestureShortcuts': gestureShortcuts,
        'slidersOnRight': slidersOnRight,
        'favoriteTools': favoriteTools,
        'accentColorIndex': accentColorIndex,
        'surfaceTheme': surfaceTheme.index,
        'isDarkMode': surfaceTheme.isDark,
        'workspaceMode': workspaceMode.index,
        'isProUnlocked': isProUnlocked,
        'autoRenewSubscription': autoRenewSubscription,
        'subscriptionExpiresAtIso': subscriptionExpiresAtIso,
        'languageCode': language.code,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final toneIdx = (json['paperTone'] as int? ?? 0)
        .clamp(0, PaperTone.values.length - 1);
    final texIdx = (json['paperTexture'] as int? ?? 1)
        .clamp(0, PaperTextureKind.values.length - 1);
    final savedSurfaceIdx = json['surfaceTheme'] as int?;
    final legacyDark = json['isDarkMode'] as bool?;
    final surfaceTheme = savedSurfaceIdx != null
        ? SurfaceTheme.values[
            savedSurfaceIdx.clamp(0, SurfaceTheme.values.length - 1)]
        : (legacyDark == false
            ? SurfaceTheme.atelierLight
            : SurfaceTheme.obsidianPro);
    final modeIdx = (json['workspaceMode'] as int? ?? WorkspaceMode.studio.index)
        .clamp(0, WorkspaceMode.values.length - 1);
    final rawFavs = json['favoriteTools'] as List<dynamic>?;
    final favs = rawFavs == null
        ? defaultFavoriteTools
        : rawFavs.whereType<String>().toList(growable: false);
    return AppSettings(
      defaultBrushSize: (json['defaultBrushSize'] as num?)?.toDouble() ?? 22.0,
      defaultOpacity: (json['defaultOpacity'] as num?)?.toDouble() ?? 1.0,
      paperTone: PaperTone.values[toneIdx],
      paperTexture: PaperTextureKind.values[texIdx],
      hapticFeedback: json['hapticFeedback'] as bool? ?? true,
      confirmClear: json['confirmClear'] as bool? ?? true,
      dailyReminders: json['dailyReminders'] as bool? ?? true,
      gestureShortcuts: json['gestureShortcuts'] as bool? ?? true,
      slidersOnRight: json['slidersOnRight'] as bool? ?? false,
      favoriteTools: favs.isEmpty ? defaultFavoriteTools : favs,
      accentColorIndex: json['accentColorIndex'] as int? ?? 0,
      surfaceTheme: surfaceTheme,
      workspaceMode: WorkspaceMode.values[modeIdx],
      isProUnlocked: json['isProUnlocked'] as bool? ?? false,
      autoRenewSubscription: json['autoRenewSubscription'] as bool? ?? true,
      subscriptionExpiresAtIso: json['subscriptionExpiresAtIso'] as String?,
      language: AppLanguage.fromCode(json['languageCode'] as String?),
    );
  }
}

class GalleryArtwork {
  const GalleryArtwork({
    required this.id,
    required this.pageIndex,
    this.pageId = '',
    required this.pageTitle,
    required this.imagePath,
    required this.createdAtIso,
    required this.isFavorite,
    required this.sourceTag,
    this.isColored,
    this.layerPath = '',
    this.paperColorValue,
    this.paperTextureIndex,
    this.finishingEffectIndex,
    this.effectIntensity,
    this.canvasPresetIndex,
    this.stickersJson = const <Map<String, dynamic>>[],
  });

  final String id;
  final int pageIndex;
  final String pageId;
  final String pageTitle;
  final String imagePath;
  final String createdAtIso;
  final bool isFavorite;
  final String sourceTag; // 'studio', 'daily', 'event'
  final bool? isColored;
  final String layerPath;
  final int? paperColorValue;
  final int? paperTextureIndex;
  final int? finishingEffectIndex;
  final double? effectIntensity;
  final int? canvasPresetIndex;
  final List<Map<String, dynamic>> stickersJson;

  bool get isColoredWork {
    if (isColored != null) return isColored!;
    if (paperColorValue == null) return true;
    return layerPath.isNotEmpty || stickersJson.isNotEmpty;
  }

  GalleryArtwork copyWith({
    bool? isFavorite,
    int? pageIndex,
    String? pageId,
  }) {
    return GalleryArtwork(
      id: id,
      pageIndex: pageIndex ?? this.pageIndex,
      pageId: pageId ?? this.pageId,
      pageTitle: pageTitle,
      imagePath: imagePath,
      createdAtIso: createdAtIso,
      isFavorite: isFavorite ?? this.isFavorite,
      sourceTag: sourceTag,
      isColored: isColored,
      layerPath: layerPath,
      paperColorValue: paperColorValue,
      paperTextureIndex: paperTextureIndex,
      finishingEffectIndex: finishingEffectIndex,
      effectIntensity: effectIntensity,
      canvasPresetIndex: canvasPresetIndex,
      stickersJson: stickersJson,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pageIndex': pageIndex,
        if (pageId.isNotEmpty) 'pageId': pageId,
        'pageTitle': pageTitle,
        'imagePath': imagePath,
        'createdAtIso': createdAtIso,
        'isFavorite': isFavorite,
        'sourceTag': sourceTag,
        if (isColored != null) 'isColored': isColored,
        if (layerPath.isNotEmpty) 'layerPath': layerPath,
        if (paperColorValue != null) 'paperColorValue': paperColorValue,
        if (paperTextureIndex != null) 'paperTextureIndex': paperTextureIndex,
        if (finishingEffectIndex != null)
          'finishingEffectIndex': finishingEffectIndex,
        if (effectIntensity != null) 'effectIntensity': effectIntensity,
        if (canvasPresetIndex != null) 'canvasPresetIndex': canvasPresetIndex,
        if (stickersJson.isNotEmpty) 'stickersJson': stickersJson,
      };

  factory GalleryArtwork.fromJson(Map<String, dynamic> json) => GalleryArtwork(
        id: json['id'] as String? ?? '',
        pageIndex: json['pageIndex'] as int? ?? 0,
        pageId: json['pageId'] as String? ?? '',
        pageTitle: json['pageTitle'] as String? ?? 'Artwork',
        imagePath: json['imagePath'] as String? ?? '',
        createdAtIso:
            json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
        isFavorite: json['isFavorite'] as bool? ?? false,
        sourceTag: json['sourceTag'] as String? ?? 'studio',
        isColored: json['isColored'] as bool?,
        layerPath: json['layerPath'] as String? ?? '',
        paperColorValue: json['paperColorValue'] as int?,
        paperTextureIndex: json['paperTextureIndex'] as int?,
        finishingEffectIndex: json['finishingEffectIndex'] as int?,
        effectIntensity: (json['effectIntensity'] as num?)?.toDouble(),
        canvasPresetIndex: json['canvasPresetIndex'] as int?,
        stickersJson: (json['stickersJson'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .toList(growable: false) ??
            const <Map<String, dynamic>>[],
      );
}

/// Captures the editable paint layer, paper/finish settings, and placed stickers
/// so reopening any saved version in My Works restores full editing state.
class EditableCanvasSnapshot {
  const EditableCanvasSnapshot({
    this.paintLayerBytes,
    required this.paperColorValue,
    required this.paperTextureIndex,
    required this.finishingEffectIndex,
    required this.effectIntensity,
    required this.canvasPresetIndex,
    required this.stickers,
  });

  final Uint8List? paintLayerBytes;
  final int paperColorValue;
  final int paperTextureIndex;
  final int finishingEffectIndex;
  final double effectIntensity;
  final int canvasPresetIndex;
  final List<Map<String, dynamic>> stickers;
}

class DailyChallengeDef {
  const DailyChallengeDef({
    required this.id,
    required this.title,
    required this.prompt,
    required this.pageIndex,
    required this.suggestedSwatches,
    required this.rewardBadge,
    required this.recommendedTool,
  });

  final String id;
  final String title;
  final String prompt;
  final int pageIndex;
  final List<AppSwatch> suggestedSwatches;
  final String rewardBadge;
  final BrushTool recommendedTool;
}

class ColoringEventDef {
  const ColoringEventDef({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.pageIndex,
    required this.daysRemaining,
    required this.accentColor,
    required this.badgeLabel,
    required this.participantsLabel,
    required this.milestones,
    required this.featuredSwatch,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final int pageIndex;
  final int daysRemaining;
  final Color accentColor;
  final String badgeLabel;
  final String participantsLabel;
  final List<String> milestones;
  final AppSwatch featuredSwatch;
}
