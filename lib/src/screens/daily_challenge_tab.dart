import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/events_and_challenges_data.dart';
import '../engine/app_state_controller.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/page_thumbnail.dart';
import '../widgets/swatch_preview.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class DailyChallengeTab extends StatelessWidget {
  const DailyChallengeTab({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
    required this.onStartChallenge,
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
  }) onStartChallenge;
  final VoidCallback? onOpenAccount;

  @override
  Widget build(BuildContext context) {
    final today = EventsAndChallengesData.todaysChallenge;
    final page = ColoringPages.all[today.pageIndex];
    final isDone = appState.isTodayChallengeCompleted;
    final colors = themeController.colors;
    final accent = colors.accent;

    final now = DateTime.now();
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayWeekdayIdx = now.weekday - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        AtelierHeaderBar(
          appState: appState,
          themeController: themeController,
          atmosphere: atmosphere,
          sectionTitle: 'Daily Ritual',
          onOpenAccount: onOpenAccount,
        ),
        const SizedBox(height: 12),
        // Streak Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFEA580C),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${appState.streakCount} Day Streak',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          isDone
                              ? 'Today’s challenge is complete! Great work!'
                              : 'Color & save today’s artwork to grow your streak.',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final isToday = i == todayWeekdayIdx;
                  final lit = (isToday && isDone) ||
                      (i < todayWeekdayIdx &&
                          (todayWeekdayIdx - i) <= appState.streakCount - (isDone ? 1 : 0));
                  return Column(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: lit
                              ? const Color(0xFFEA580C)
                              : isToday
                                  ? accent.withValues(alpha: 0.14)
                                  : const Color(0xFFF1F5F9),
                          border: isToday && !lit
                              ? Border.all(color: accent, width: 2)
                              : null,
                        ),
                        child: Icon(
                          lit
                              ? Icons.check_rounded
                              : Icons.circle,
                          size: lit ? 18 : 8,
                          color: lit
                              ? Colors.white
                              : isToday
                                  ? accent
                                  : const Color(0xFFCBD5E1),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weekdays[i],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isToday
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Today's Spotlight Challenge
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'TODAY • ${today.rewardBadge.toUpperCase()}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isDone)
                    const Chip(
                      label: Text('Completed'),
                      avatar: Icon(Icons.verified_rounded,
                          size: 16, color: Color(0xFF059669)),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 106,
                    height: 132,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: ColoringPageThumbnail(page: page),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          today.title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Page: ${page.title}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          today.prompt,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(today.recommendedTool.icon,
                                size: 15, color: colors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              'Try ${today.recommendedTool.label}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),
              const Text(
                'Suggested Swatches (tap any to start with it)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: today.suggestedSwatches.map((swatch) {
                  return GestureDetector(
                    onTap: () => onStartChallenge(
                      pageIndex: today.pageIndex,
                      sourceTag: 'daily',
                      challengeMode: true,
                      initialSwatch: swatch,
                      initialTool: today.recommendedTool,
                    ),
                    child: SwatchPreviewTile(
                      swatch: swatch,
                      size: 42,
                      borderRadius: 12,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onStartChallenge(
                        pageIndex: today.pageIndex,
                        sourceTag: 'daily',
                        challengeMode: true,
                        initialSwatch: today.suggestedSwatches.first,
                        initialTool: today.recommendedTool,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      icon: const Icon(Icons.brush_rounded),
                      label: Text(
                        isDone ? 'Color Again' : 'Start Daily Challenge',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  if (!isDone) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => appState.markTodayChallengeCompleted(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                      ),
                      child: const Text('Check In'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        const Text(
          'Challenge Rotation',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),

        ...EventsAndChallengesData.dailyChallenges.map((c) {
          final isCurrent = c.id == today.id;
          final cPage = ColoringPages.all[c.pageIndex];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: colors.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isCurrent ? accent : colors.border,
                width: isCurrent ? 1.8 : 1,
              ),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: accent.withValues(alpha: 0.12),
                child: Icon(cPage.icon, color: accent),
              ),
              title: Text(
                c.title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: Text(
                '${cPage.title} • Badge: ${c.rewardBadge}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: TextButton(
                onPressed: () => onStartChallenge(
                  pageIndex: c.pageIndex,
                  sourceTag: 'daily',
                  challengeMode: isCurrent,
                  initialSwatch: c.suggestedSwatches.first,
                  initialTool: c.recommendedTool,
                ),
                child: const Text('Try'),
              ),
            ),
          );
        }),
      ],
    );
  }
}
