import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/events_and_challenges_data.dart';
import '../engine/app_state_controller.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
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
    this.scrollController,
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
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final today = EventsAndChallengesData.todaysChallenge;
    final page = ColoringPages.all[today.pageIndex];
    final isDone = appState.isTodayChallengeCompleted;
    final colors = themeController.colors;
    final accent = colors.accent;

    final now = DateTime.now();
    final str = AppStrings.current;
    final weekdays = str.weekdayHeaders;
    final todayWeekdayIdx = now.weekday - 1;
    final milestoneProgress = ((appState.streakCount % 7) / 7.0).clamp(0.0, 1.0);
    final daysToMilestone = 7 - (appState.streakCount % 7);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        AtelierHeaderBar(
          appState: appState,
          themeController: themeController,
          atmosphere: atmosphere,
          sectionTitle: str.dailyRitualTitle,
          onOpenAccount: onOpenAccount,
        ),
        const SizedBox(height: 14),

        // ── Streak & Weekly Milestone Card ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colors.surface,
                accent.withValues(alpha: colors.isDark ? 0.14 : 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Image.asset(
                      'assets/stickers/christmas_colored/jingle_bell.png',
                      fit: BoxFit.contain,
                      cacheWidth: 140,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                              '${appState.streakCount} ${str.dayStreakSuffix}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: colors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                '$daysToMilestone ${str.toGoldSuffix}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isDone ? str.ritualDoneMsg : str.ritualTodoMsg,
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
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: milestoneProgress == 0 && appState.streakCount > 0
                      ? 1.0
                      : milestoneProgress,
                  minHeight: 7,
                  backgroundColor: colors.surfaceMuted,
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final isToday = i == todayWeekdayIdx;
                  final lit = (isToday && isDone) ||
                      (i < todayWeekdayIdx &&
                          (todayWeekdayIdx - i) <=
                              appState.streakCount - (isDone ? 1 : 0));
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
                                  : colors.surfaceMuted,
                          border: isToday && !lit
                              ? Border.all(color: accent, width: 2)
                              : null,
                        ),
                        child: Icon(
                          lit ? Icons.check_rounded : Icons.circle,
                          size: lit ? 18 : 8,
                          color: lit
                              ? Colors.white
                              : isToday
                                  ? accent
                                  : colors.textSecondary
                                      .withValues(alpha: 0.45),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weekdays[i],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isToday
                              ? colors.textPrimary
                              : colors.textSecondary,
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

        // ── Today's Spotlight Challenge Hero Card ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'TODAY • ${today.rewardBadge.toUpperCase()}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isDone)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: Color(0xFF059669),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 112,
                    height: 140,
                    decoration: BoxDecoration(
                      color: page.isSticker ? Colors.transparent : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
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
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: colors.textPrimary,
                            height: 1.15,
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
                            height: 1.38,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                today.recommendedTool.icon,
                                size: 14,
                                color: accent,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Recommended: ${today.recommendedTool.label}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ritual Tip: Tap any color swatch below to launch straight into Studio pre-loaded with that shade.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              Text(
                str.suggestedRitualPalette,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SwatchPreviewTile(
                          swatch: swatch,
                          size: 44,
                          borderRadius: 12,
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          width: 48,
                          child: Text(
                            swatch.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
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
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(Icons.brush_rounded, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isDone ? str.colorFreshBtn : str.startTodaysRitual,
                          maxLines: 1,
                          softWrap: false,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                  if (!isDone) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => appState.markTodayChallengeCompleted(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        str.checkIn,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        _DailyRitualCalendarSection(
          now: now,
          colors: colors,
          accent: accent,
          appState: appState,
          onStartDay: (dayDate, challenge) => onStartChallenge(
            pageIndex: challenge.pageIndex,
            sourceTag: 'daily',
            challengeMode:
                dayDate.year == now.year &&
                dayDate.month == now.month &&
                dayDate.day == now.day,
            initialSwatch: challenge.suggestedSwatches.first,
            initialTool: challenge.recommendedTool,
          ),
        ),
      ],
    );
  }
}

class _DailyRitualCalendarSection extends StatelessWidget {
  const _DailyRitualCalendarSection({
    required this.now,
    required this.colors,
    required this.accent,
    required this.appState,
    required this.onStartDay,
  });

  final DateTime now;
  final AppThemeColors colors;
  final Color accent;
  final AppStateController appState;
  final void Function(DateTime date, DailyChallengeDef challenge) onStartDay;

  @override
  Widget build(BuildContext context) {
    final str = AppStrings.current;
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final leadingBlanks = firstOfMonth.weekday - 1;
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final totalCells = leadingBlanks + daysInMonth;
    final monthLabel = '${str.monthNames[now.month - 1]} ${now.year}';
    final weekdayHeaders = str.weekdayHeaders;

    return Container(
      key: const ValueKey('section_daily_ritual_calendar'),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      str.dailyRitualCalendarTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      monthLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.28)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.nightlight_round, size: 12, color: accent),
                    const SizedBox(width: 4),
                    Text(
                      str.midnightRevealBadge,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: weekdayHeaders
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) {
                return const SizedBox.shrink();
              }
              final day = index - leadingBlanks + 1;
              final dayDate = DateTime(now.year, now.month, day);
              final isFuture = day > now.day;
              final isToday = day == now.day;
              final isDone = !isFuture && appState.isChallengeCompletedOn(dayDate);
              final challenge = EventsAndChallengesData.challengeForDate(dayDate);
              final dotColor = challenge.suggestedSwatches.isNotEmpty
                  ? challenge.suggestedSwatches.first.representativeColor
                  : accent;

              return GestureDetector(
                key: ValueKey('calendar_day_$day'),
                onTap: () {
                  if (isFuture) {
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(str.dayUnlocksMidnight(day)),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    return;
                  }
                  onStartDay(dayDate, challenge);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isFuture
                        ? colors.surfaceMuted.withValues(alpha: 0.45)
                        : isToday
                        ? accent.withValues(alpha: 0.16)
                        : isDone
                        ? const Color(0xFF16A34A).withValues(alpha: 0.14)
                        : colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isToday
                          ? accent
                          : isDone
                          ? const Color(0xFF16A34A).withValues(alpha: 0.5)
                          : colors.border,
                      width: isToday ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
                          color: isFuture
                              ? colors.textSecondary
                              : isToday
                              ? accent
                              : colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isFuture)
                        Icon(
                          Icons.lock_rounded,
                          size: 11,
                          color: colors.textSecondary,
                        )
                      else if (isDone)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 12,
                          color: Color(0xFF16A34A),
                        )
                      else
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isToday ? accent : dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surfaceMuted.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.schedule_rounded, size: 15, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    str.calendarFooterNote,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.3,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
