import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'src/engine/app_state_controller.dart';
import 'src/engine/canvas_controller.dart';
import 'src/screens/auth_screen.dart';
import 'src/screens/main_shell_screen.dart';
import 'src/theme/app_theme.dart';
import 'src/theme/seasonal_atmosphere.dart';
import 'src/widgets/brush_haven_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(const ColoringStudioApp());
}

class ColoringStudioApp extends StatefulWidget {
  const ColoringStudioApp({super.key});

  @override
  State<ColoringStudioApp> createState() => _ColoringStudioAppState();
}

class _ColoringStudioAppState extends State<ColoringStudioApp> {
  late final AppStateController _appState;
  late final ColoringCanvasController _canvasController;
  late final SeasonalAtmosphereProvider _atmosphere;
  late final AppThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _appState = AppStateController();
    _canvasController = ColoringCanvasController();
    _atmosphere = SeasonalAtmosphereProvider();
    _themeController = AppThemeController(atmosphere: _atmosphere);
    _appState.addListener(_syncSettingsToControllers);
    _appState.init();
  }

  void _syncSettingsToControllers() {
    _canvasController.applySettings(_appState.settings);
    _themeController.setSurfaceTheme(_appState.settings.surfaceTheme);
  }

  @override
  void dispose() {
    _appState.removeListener(_syncSettingsToControllers);
    _appState.dispose();
    _canvasController.dispose();
    _themeController.dispose();
    _atmosphere.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_appState, _themeController, _atmosphere]),
      builder: (context, _) {
        final surface = _themeController.surfaceTheme;
        return MaterialApp(
          title: 'BrushHaven',
          debugShowCheckedModeBanner: false,
          theme: _themeController.buildThemeData(
            surface == SurfaceTheme.softSilk
                ? SurfaceTheme.softSilk
                : SurfaceTheme.atelierLight,
          ),
          darkTheme: _themeController.buildThemeData(SurfaceTheme.obsidianPro),
          themeMode: surface.isDark ? ThemeMode.dark : ThemeMode.light,
          home: !_appState.isInitialized
              ? Scaffold(
                  backgroundColor: _themeController.colors.background,
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BrushHavenBadge(size: 76),
                        const SizedBox(height: 16),
                        Text(
                          'BrushHaven',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: _themeController.colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        CircularProgressIndicator(
                          color: _themeController.colors.accent,
                        ),
                      ],
                    ),
                  ),
                )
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
        );
      },
    );
  }
}
