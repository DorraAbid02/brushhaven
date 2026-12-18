import 'package:material_ui/material_ui.dart';
import '../../data/stories_data.dart';
import '../../engine/app_state_controller.dart';
import '../../l10n/app_strings.dart';
import '../../theme/art_desk_theme.dart';
import 'pro_unlock_sheet.dart';

/// Launches the dedicated Story Packs purchase wall (€1.00 per pack forever).
/// Stories are sold strictly as permanent packs and are never part of Monthly PRO.
Future<void> showStoryPacksPaywall({
  required BuildContext context,
  required AppThemeColors colors,
  required AppStateController appState,
  String? initialStoryId,
  VoidCallback? onUnlocked,
}) async {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => StoryPacksPaywallScreen(
        colors: colors,
        appState: appState,
        initialStoryId: initialStoryId,
        onUnlocked: onUnlocked,
      ),
    ),
  );
}

class StoryPacksPaywallScreen extends StatefulWidget {
  const StoryPacksPaywallScreen({
    super.key,
    required this.colors,
    required this.appState,
    this.initialStoryId,
    this.onUnlocked,
  });

  final AppThemeColors colors;
  final AppStateController appState;
  final String? initialStoryId;
  final VoidCallback? onUnlocked;

  @override
  State<StoryPacksPaywallScreen> createState() =>
      _StoryPacksPaywallScreenState();
}

class _StoryPacksPaywallScreenState extends State<StoryPacksPaywallScreen> {
  late final Set<String> _selectedIds;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = <String>{};
    final initial = widget.initialStoryId;
    if (initial != null &&
        StoriesData.bookForId(initial) != null &&
        !widget.appState.isStoryPackPurchased(initial)) {
      _selectedIds.add(initial);
    } else {
      for (final book in StoriesData.all) {
        if (!widget.appState.isStoryPackPurchased(book.id)) {
          _selectedIds.add(book.id);
          break;
        }
      }
    }
  }

  List<StoryBookDef> get _unownedBooks => StoriesData.all
      .where((b) => !widget.appState.isStoryPackPurchased(b.id))
      .toList(growable: false);

  StoryBookDef get _heroBook {
    if (widget.initialStoryId != null) {
      final b = StoriesData.bookForId(widget.initialStoryId!);
      if (b != null) return b;
    }
    if (_selectedIds.isNotEmpty) {
      final b = StoriesData.bookForId(_selectedIds.first);
      if (b != null) return b;
    }
    return StoriesData.all.first;
  }

  void _toggleSelection(String storyId) {
    if (widget.appState.isStoryPackPurchased(storyId)) return;
    setState(() {
      if (_selectedIds.contains(storyId)) {
        _selectedIds.remove(storyId);
      } else {
        _selectedIds.add(storyId);
      }
    });
  }

  void _toggleSelectAll() {
    final unowned = _unownedBooks;
    if (unowned.isEmpty) return;
    setState(() {
      if (_selectedIds.length == unowned.length) {
        _selectedIds.clear();
      } else {
        _selectedIds
          ..clear()
          ..addAll(unowned.map((b) => b.id));
      }
    });
  }

  Future<void> _submitPurchase() async {
    if (_busy || _selectedIds.isEmpty) return;
    final allowed = await ensureAccountForPurchase(
      context: context,
      appState: widget.appState,
      colors: widget.colors,
    );
    if (!allowed || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final ok = await widget.appState.purchaseStoryPacks(_selectedIds);
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      return;
    }
    final count = _selectedIds.length;
    final launchCallback = widget.onUnlocked;
    Navigator.of(context).pop();
    if (launchCallback != null) {
      launchCallback();
    } else if (messenger != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              count == 1
                  ? 'Story pack unlocked forever!'
                  : '$count story packs unlocked forever!',
            ),
          ),
        );
    }
  }

  void _handleRestore() {
    final owned = widget.appState.ownedStoryPacks.length;
    final msg = owned > 0
        ? 'Restored $owned story pack(s) owned forever.'
        : 'No purchased story packs found on this account.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(msg),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final s = AppStrings.current;
    final skyTop = colors.isDark
        ? Color.lerp(colors.background, colors.accent, 0.24)!
        : Color.lerp(const Color(0xFFFFFFFF), colors.accent, 0.26)!;
    final ctaBg = colors.isDark ? Colors.white : const Color(0xFF0A0A0D);
    final ctaFg = colors.isDark ? const Color(0xFF0A0A0D) : Colors.white;
    final heroBook = _heroBook;
    final unownedCount = _unownedBooks.length;
    final selectedCount = _selectedIds.length;
    final totalEur = selectedCount * StoryBookDef.packPriceEur;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [skyTop, colors.surface, colors.surface],
            stops: const [0.0, 0.34, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Close (X) and Restore
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      key: const ValueKey('btn_story_paywall_close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 24,
                        color: colors.textSecondary,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('btn_story_paywall_restore'),
                      onPressed: _handleRestore,
                      child: Text(
                        s.restoreLabel,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'BrushHaven ',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.6,
                                  color: colors.textPrimary,
                                ),
                              ),
                              TextSpan(
                                text: s.storyPaywallTitleAccent,
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                  color: colors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.storyPaywallSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Storybook Cover + Festive Stickers Collage
                      SizedBox(
                        height: 138,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 188,
                              height: 138,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    colors.accent.withValues(alpha: 0.14),
                                    colors.surface.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(-78, 8),
                              child: Transform.rotate(
                                angle: -0.14,
                                child: Image.asset(
                                  'assets/stickers/christmas_colored/snowman.png',
                                  width: 78,
                                  height: 78,
                                  cacheWidth: 200,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(78, 8),
                              child: Transform.rotate(
                                angle: 0.14,
                                child: Image.asset(
                                  'assets/stickers/christmas_colored/reindeer.png',
                                  width: 76,
                                  height: 76,
                                  cacheWidth: 200,
                                ),
                              ),
                            ),
                            Container(
                              width: 108,
                              height: 136,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: colors.border,
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  heroBook.coverInspoAssetPath,
                                  fit: BoxFit.cover,
                                  cacheWidth: 300,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 26,
                              bottom: 2,
                              child: Image.asset(
                                'assets/stickers/christmas_colored/jingle_bell.png',
                                width: 46,
                                height: 46,
                                cacheWidth: 150,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Speech-bubble highlight banner
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              s.storyPaywallBubble,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          CustomPaint(
                            size: const Size(14, 7),
                            painter: _DownTrianglePainter(colors.accent),
                          ),
                        ],
                      ),

                      if (unownedCount > 1)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: const ValueKey('btn_story_paywall_select_all'),
                            onPressed: _toggleSelectAll,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: colors.accent,
                            ),
                            icon: Icon(
                              _selectedIds.length == unownedCount
                                  ? Icons.deselect_rounded
                                  : Icons.select_all_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _selectedIds.length == unownedCount
                                  ? s.clearAllLabel
                                  : '${s.selectAllLabel} ($unownedCount)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 6),

                      // Multi-select Story Pack cards (€1.00 each, permanent forever)
                      for (final book in StoriesData.all) ...[
                        _StoryPackSelectableCard(
                          key: ValueKey('story_pack_option_${book.id}'),
                          book: book,
                          colors: colors,
                          owned: widget.appState.isStoryPackPurchased(book.id),
                          selected: _selectedIds.contains(book.id),
                          ownedLabel: s.ownedForeverLabel,
                          onTap: () => _toggleSelection(book.id),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom Pinned Trust Line + Multi-Pack Purchase CTA + Footer
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(
                      color: colors.border.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.appState.isGuestUser)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colors.accent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lock_person_rounded,
                                size: 16,
                                color: colors.accent,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.guestProBlockedHint,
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
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 15,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            s.storyPaywallTrustLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        key: const ValueKey('btn_story_paywall_continue'),
                        onPressed:
                            (_busy || selectedCount == 0) ? null : _submitPurchase,
                        style: FilledButton.styleFrom(
                          backgroundColor: ctaBg,
                          foregroundColor: ctaFg,
                          disabledBackgroundColor: colors.border,
                          disabledForegroundColor: colors.textSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: Text(
                          unownedCount == 0
                              ? s.allStoryPacksOwnedCta
                              : selectedCount == 0
                                  ? s.selectStoryPacksCta
                                  : 'Unlock $selectedCount ${selectedCount == 1 ? s.packWordSingular : s.packWordPlural} • €${totalEur.toStringAsFixed(2)} Forever',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      s.storyPaywallFooter,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.3,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryPackSelectableCard extends StatelessWidget {
  const _StoryPackSelectableCard({
    super.key,
    required this.book,
    required this.colors,
    required this.owned,
    required this.selected,
    required this.ownedLabel,
    required this.onTap,
  });

  final StoryBookDef book;
  final AppThemeColors colors;
  final bool owned;
  final bool selected;
  final String ownedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeBorder = owned
        ? const Color(0xFF16A34A)
        : selected
            ? colors.accent
            : colors.border;

    return Material(
      color: owned
          ? const Color(0xFF16A34A).withValues(alpha: 0.06)
          : selected
              ? colors.accent.withValues(alpha: colors.isDark ? 0.14 : 0.07)
              : colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: owned ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: activeBorder,
              width: (owned || selected) ? 2.0 : 1.1,
            ),
          ),
          child: Row(
            children: [
              // Multi-select checkbox or owned badge icon
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: owned
                      ? const Color(0xFF16A34A)
                      : selected
                          ? colors.accent
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: owned
                        ? const Color(0xFF16A34A)
                        : selected
                            ? colors.accent
                            : colors.border,
                    width: 1.8,
                  ),
                ),
                child: (owned || selected)
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  book.coverInspoAssetPath,
                  width: 44,
                  height: 54,
                  cacheWidth: 160,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.chapters.length} scenes • ${book.subtitle}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (owned)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    ownedLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      StoryBookDef.packPriceLabel,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      'Forever',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DownTrianglePainter extends CustomPainter {
  const _DownTrianglePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DownTrianglePainter old) => old.color != color;
}
