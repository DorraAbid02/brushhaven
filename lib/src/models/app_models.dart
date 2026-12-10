import 'package:material_ui/material_ui.dart';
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
    this.surfaceTheme = SurfaceTheme.atelierLight,
    this.workspaceMode = WorkspaceMode.studio,
    this.isProUnlocked = false,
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
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final toneIdx = (json['paperTone'] as int? ?? 0)
        .clamp(0, PaperTone.values.length - 1);
    final texIdx = (json['paperTexture'] as int? ?? 1)
        .clamp(0, PaperTextureKind.values.length - 1);
    final savedSurfaceIdx = json['surfaceTheme'] as int?;
    final legacyDark = json['isDarkMode'] as bool? ?? false;
    final surfaceTheme = savedSurfaceIdx != null
        ? SurfaceTheme.values[
            savedSurfaceIdx.clamp(0, SurfaceTheme.values.length - 1)]
        : (legacyDark ? SurfaceTheme.obsidianPro : SurfaceTheme.atelierLight);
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
    );
  }
}

class GalleryArtwork {
  const GalleryArtwork({
    required this.id,
    required this.pageIndex,
    required this.pageTitle,
    required this.imagePath,
    required this.createdAtIso,
    required this.isFavorite,
    required this.sourceTag,
  });

  final String id;
  final int pageIndex;
  final String pageTitle;
  final String imagePath;
  final String createdAtIso;
  final bool isFavorite;
  final String sourceTag; // 'studio', 'daily', 'event'

  GalleryArtwork copyWith({
    bool? isFavorite,
  }) {
    return GalleryArtwork(
      id: id,
      pageIndex: pageIndex,
      pageTitle: pageTitle,
      imagePath: imagePath,
      createdAtIso: createdAtIso,
      isFavorite: isFavorite ?? this.isFavorite,
      sourceTag: sourceTag,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pageIndex': pageIndex,
        'pageTitle': pageTitle,
        'imagePath': imagePath,
        'createdAtIso': createdAtIso,
        'isFavorite': isFavorite,
        'sourceTag': sourceTag,
      };

  factory GalleryArtwork.fromJson(Map<String, dynamic> json) => GalleryArtwork(
        id: json['id'] as String? ?? '',
        pageIndex: json['pageIndex'] as int? ?? 0,
        pageTitle: json['pageTitle'] as String? ?? 'Artwork',
        imagePath: json['imagePath'] as String? ?? '',
        createdAtIso:
            json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
        isFavorite: json['isFavorite'] as bool? ?? false,
        sourceTag: json['sourceTag'] as String? ?? 'studio',
      );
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
