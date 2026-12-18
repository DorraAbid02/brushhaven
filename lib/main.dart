import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'src/engine/app_state_controller.dart';
import 'src/engine/canvas_controller.dart';
import 'src/l10n/app_strings.dart';
import 'src/screens/auth_screen.dart';
import 'src/screens/main_shell_screen.dart';
import 'src/theme/app_theme.dart';
import 'src/theme/seasonal_atmosphere.dart';
import 'src/widgets/artistic_splash_loader.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(
    const ColoringStudioApp(
      splashDuration: Duration(milliseconds: 850),
    ),
  );
}

class ColoringStudioApp extends StatefulWidget {
  const ColoringStudioApp({
    super.key,
    this.splashDuration = Duration.zero,
  });

  final Duration splashDuration;

  @override
  State<ColoringStudioApp> createState() => _ColoringStudioAppState();
}

class _ColoringStudioAppState extends State<ColoringStudioApp> {
  late final AppStateController _appState;
  late final ColoringCanvasController _canvasController;
  late final SeasonalAtmosphereProvider _atmosphere;
  late final AppThemeController _themeController;
  bool _splashElapsed = false;
  Timer? _splashTimer;
  String? _lastSyncedUserId;

  late final ValueNotifier<int> _shellRevision = ValueNotifier<int>(0);
  AppLanguage? _lastShellLang;
  SurfaceTheme? _lastShellSurface;
  bool? _lastShellInit;
  bool? _lastShellSignedIn;
  AppSeason? _lastShellSeason;

  @override
  void initState() {
    super.initState();
    _appState = AppStateController();
    AppStrings.setLanguage(_appState.settings.language);
    _canvasController = ColoringCanvasController(deferInitialLoad: true);
    _atmosphere = SeasonalAtmosphereProvider();
    _themeController = AppThemeController(atmosphere: _atmosphere);
    _lastSyncedUserId = _appState.currentUser?.id;
    _lastShellLang = _appState.settings.language;
    _lastShellSurface = _themeController.surfaceTheme;
    _lastShellInit = _appState.isInitialized;
    _lastShellSignedIn = _appState.isSignedIn;
    _lastShellSeason = _atmosphere.season;
    _appState.addListener(_syncSettingsToControllers);
    _themeController.addListener(_maybeBumpShell);
    _atmosphere.addListener(_maybeBumpShell);
    _appState.init();
    if (widget.splashDuration <= Duration.zero) {
      _splashElapsed = true;
    } else {
      _splashTimer = Timer(widget.splashDuration, () {
        if (mounted) {
          setState(() => _splashElapsed = true);
        }
      });
    }
  }

  void _maybeBumpShell() {
    final lang = _appState.settings.language;
    final surface = _themeController.surfaceTheme;
    final init = _appState.isInitialized;
    final signedIn = _appState.isSignedIn;
    final season = _atmosphere.season;
    if (lang != _lastShellLang ||
        surface != _lastShellSurface ||
        init != _lastShellInit ||
        signedIn != _lastShellSignedIn ||
        season != _lastShellSeason) {
      _lastShellLang = lang;
      _lastShellSurface = surface;
      _lastShellInit = init;
      _lastShellSignedIn = signedIn;
      _lastShellSeason = season;
      _shellRevision.value++;
    }
  }

  void _syncSettingsToControllers() {
    final nextUserId = _appState.currentUser?.id;
    if (nextUserId != _lastSyncedUserId) {
      final hadPreviousUser = _lastSyncedUserId != null;
      _lastSyncedUserId = nextUserId;
      if (hadPreviousUser ||
          _canvasController.inProgressPageIndices.isNotEmpty ||
          _canvasController.recentSwatches.isNotEmpty ||
          _canvasController.customPalettes.isNotEmpty) {
        _canvasController.resetForAccountSwitch();
      }
    }
    AppStrings.setLanguage(_appState.settings.language);
    _canvasController.applySettings(_appState.settings);
    _themeController.setSurfaceTheme(_appState.settings.surfaceTheme);
    _maybeBumpShell();
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _appState.removeListener(_syncSettingsToControllers);
    _themeController.removeListener(_maybeBumpShell);
    _atmosphere.removeListener(_maybeBumpShell);
    _shellRevision.dispose();
    _appState.dispose();
    _canvasController.dispose();
    _themeController.dispose();
    _atmosphere.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _shellRevision,
      builder: (context, _, _) {
        final lang = _appState.settings.language;
        AppStrings.setLanguage(lang);
        final surface = _themeController.surfaceTheme;
        final ready = _appState.isInitialized && _splashElapsed;
        return MaterialApp(
          title: 'BrushHaven',
          debugShowCheckedModeBanner: false,
          locale: Locale(lang.code),
          builder: (context, child) => Directionality(
            textDirection: lang.textDirection,
            child: child ?? const SizedBox.shrink(),
          ),
          theme: _themeController.buildThemeData(
            surface == SurfaceTheme.softSilk
                ? SurfaceTheme.softSilk
                : SurfaceTheme.atelierLight,
          ),
          darkTheme: _themeController.buildThemeData(SurfaceTheme.obsidianPro),
          themeMode: surface.isDark ? ThemeMode.dark : ThemeMode.light,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: !ready
                ? ArtisticSplashLoader(colors: _themeController.colors)
                : _appState.isSignedIn
                    ? MainShellScreen(
                        appState: _appState,
                        canvasController: _canvasController,
                        themeController: _themeController,
                        atmosphere: _atmosphere,
                      )
                    : AuthScreen(
                        appState: _appState,
                        themeController: _themeController,
                        atmosphere: _atmosphere,
                      ),
          ),
        );
      },
    );
  }
}
