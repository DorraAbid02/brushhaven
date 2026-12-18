import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../engine/app_state_controller.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../theme/seasonal_atmosphere.dart';
import '../brush_haven_logo.dart';

/// Shared clean single-row BrushHaven header bar with aligned logo + PRO tag,
/// 1-tap 3-surface theme cycler, and Profile shortcut.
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
    final surface = themeController.surfaceTheme;
    final user = appState.currentUser;
    final isPro = appState.hasMonthlySubscription;

    return SizedBox(
      height: 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BrushHavenBadge(
            size: 36,
            borderColor: colors.border,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    sectionTitle ?? 'BrushHaven',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: sectionTitle == null ? 20 : 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: colors.textPrimary,
                      height: 1.0,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  key: const ValueKey('badge_header_pro'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: isPro
                        ? const LinearGradient(
                            colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                          )
                        : null,
                    color: isPro ? null : colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(7),
                    border: isPro
                        ? null
                        : Border.all(color: colors.border),
                  ),
                  child: Text(
                    isPro ? 'PRO' : AppStrings.current.standardBadge,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      height: 1.0,
                      color: isPro ? Colors.white : colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (trailingAction != null) ...[
            trailingAction!,
            const SizedBox(width: 6),
          ],
          SizedBox(
            width: 38,
            height: 38,
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: colors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('btn_surface_theme_cycle'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  final next = themeController.cycleSurfaceTheme();
                  appState.updateSettings(
                    appState.settings.copyWith(surfaceTheme: next),
                  );
                },
                child: Tooltip(
                  message:
                      'Surface Theme: ${surface.label} (tap to switch: Light / Obsidian / Soft Silk)',
                  child: Center(
                    child: Icon(
                      surface.icon,
                      size: 19,
                      color: colors.accent,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (onOpenAccount != null) ...[
            const SizedBox(width: 6),
            SizedBox(
              width: 38,
              height: 38,
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('btn_header_account'),
                  onTap: onOpenAccount,
                  child: Center(
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: user?.avatarColor ?? colors.accent,
                      child: Icon(
                        user?.avatarIcon ?? Icons.person_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
