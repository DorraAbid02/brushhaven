import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/events_and_challenges_data.dart';
import '../engine/app_state_controller.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/swatch_preview.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class EventsTab extends StatelessWidget {
  const EventsTab({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
    required this.onOpenEventStudio,
    this.onOpenAccount,
  });

  final AppStateController appState;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final void Function({
    required int pageIndex,
    String sourceTag,
    bool challengeMode,
    String? eventId,
    AppSwatch? initialSwatch,
    BrushTool? initialTool,
  }) onOpenEventStudio;
  final VoidCallback? onOpenAccount;

  @override
  Widget build(BuildContext context) {
    final colors = themeController.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        AtelierHeaderBar(
          appState: appState,
          themeController: themeController,
          atmosphere: atmosphere,
          sectionTitle: 'Events',
          onOpenAccount: onOpenAccount,
        ),
        const SizedBox(height: 6),
        Text(
          'Join seasonal festivals, complete milestone checklists, and collect badges.',
          style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
        ),
        const SizedBox(height: 14),

        ...EventsAndChallengesData.events.map((event) {
          final joined = appState.isEventJoined(event.id);
          final doneSet = appState.completedMilestonesForEvent(event.id);
          final progress = doneSet.length / event.milestones.length;
          final page = ColoringPages.all[event.pageIndex];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: joined
                    ? event.accentColor.withValues(alpha: 0.6)
                    : colors.border,
                width: joined ? 1.8 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event Header Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: event.accentColor.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(19),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (event.id == 'ev_winter_frost')
                        Container(
                          width: 52,
                          height: 52,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: event.accentColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Image.asset(
                            'assets/stickers/christmas_colored/cocoa_mug.png',
                            fit: BoxFit.contain,
                            cacheWidth: 160,
                          ),
                        )
                      else
                        SwatchPreviewTile(
                          swatch: event.featuredSwatch,
                          size: 48,
                          borderRadius: 14,
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              event.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: event.accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () => appState.toggleJoinEvent(event.id),
                        style: FilledButton.styleFrom(
                          backgroundColor: joined
                              ? event.accentColor
                              : colors.surfaceMuted,
                          foregroundColor:
                              joined ? Colors.white : event.accentColor,
                        ),
                        child: Text(joined ? 'Joined' : 'Join'),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.group_rounded,
                              size: 15, color: colors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            event.participantsLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.workspace_premium_rounded,
                              size: 16, color: event.accentColor),
                          const SizedBox(width: 4),
                          Text(
                            'Reward: ${event.badgeLabel}',
                            style: TextStyle(
                              fontSize: 12,
                              color: event.accentColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: colors.surfaceMuted,
                          valueColor: AlwaysStoppedAnimation(event.accentColor),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Milestones
                      ...List.generate(event.milestones.length, (idx) {
                        final checked = doneSet.contains(idx);
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () =>
                              appState.toggleEventMilestone(event.id, idx),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  checked
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 19,
                                  color: checked
                                      ? event.accentColor
                                      : colors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    event.milestones[idx],
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      decoration: checked
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: checked
                                          ? colors.textSecondary
                                          : colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            if (!joined) {
                              appState.toggleJoinEvent(event.id);
                            }
                            onOpenEventStudio(
                              pageIndex: event.pageIndex,
                              sourceTag: 'event',
                              eventId: event.id,
                              initialSwatch: event.featuredSwatch,
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: event.accentColor,
                          ),
                          icon: Icon(page.icon, size: 18),
                          label: Text('Color "${page.title}" for Event'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
