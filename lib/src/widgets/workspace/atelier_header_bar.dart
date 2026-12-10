import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../engine/app_state_controller.dart';
import '../../theme/app_theme.dart';
import '../../theme/seasonal_atmosphere.dart';
import '../brush_haven_logo.dart';

/// Shared BrushHaven header bar with rounded-square brand badge, seasonal badge,
/// 1-tap 3-surface theme cycler, and quick Account/Settings shortcut.
class AtelierHeaderBar extends StatelessWidget {
  const AtelierHeaderBar({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
    this.sectionTitle,
    this.trailingAction,
    this.onOpenAccount,
  });

  final AppStateController appState;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final String? sectionTitle;
  final Widget? trailingAction;
  final VoidCallback? onOpenAccount;

  @override
  Widget build(BuildContext context) {
    final colors = themeController.colors;
    final season = atmosphere.season;
    final surface = themeController.surfaceTheme;
    final user = appState.currentUser;

    return Row(
      children: [
        BrushHavenBadge(
          size: 36,
          borderColor: colors.border,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    sectionTitle ?? 'BrushHaven',
                    style: TextStyle(
                      fontSize: sectionTitle == null ? 20 : 18.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: sectionTitle == null ? 0.2 : -0.2,
                      color: colors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: season.primaryAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: season.primaryAccent.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          season.icon,
                          size: 12,
                          color: season.primaryAccent,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            atmosphere.editionBadgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: season.primaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (user != null && sectionTitle == null) ...[
                const SizedBox(height: 2),
                Text(
                  '${user.name} • ${surface.label} • ${appState.streakCount}d streak',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailingAction != null) ...[
          trailingAction!,
          const SizedBox(width: 6),
        ],
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colors.border),
          ),
          child: IconButton(
            key: const ValueKey('btn_surface_theme_cycle'),
            tooltip:
                'Surface Theme: ${surface.label} (tap to switch: Light / Obsidian / Soft Silk)',
            onPressed: () {
              HapticFeedback.selectionClick();
              final next = themeController.cycleSurfaceTheme();
              appState.updateSettings(
                appState.settings.copyWith(surfaceTheme: next),
              );
            },
            icon: Icon(
              surface.icon,
              size: 20,
              color: colors.accent,
            ),
          ),
        ),
        if (onOpenAccount != null) ...[
          const SizedBox(width: 6),
          InkWell(
            onTap: onOpenAccount,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Center(
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: user?.avatarColor ?? colors.accent,
                  child: Icon(
                    user?.avatarIcon ?? Icons.person_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
