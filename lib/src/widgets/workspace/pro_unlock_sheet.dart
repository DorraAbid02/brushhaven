import 'package:material_ui/material_ui.dart';
import '../../engine/app_state_controller.dart';
import '../../l10n/app_strings.dart';
import '../../models/coloring_models.dart';
import '../../theme/art_desk_theme.dart';

/// Blocks guests from purchasing PRO, artworks, or individual tools and prompts
/// them to sign in or create a member account first.
Future<bool> ensureAccountForPurchase({
  required BuildContext context,
  required AppStateController appState,
  required AppThemeColors colors,
}) async {
  if (appState.canMakePurchases) return true;
  final s = AppStrings.current;
  final goSignIn = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('dialog_account_required'),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.border),
      ),
      icon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: colors.accent.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.person_add_alt_1_rounded,
          color: colors.accent,
          size: 24,
        ),
      ),
      title: Text(
        s.accountRequiredTitle,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: colors.textPrimary,
        ),
      ),
      content: Text(
        s.accountRequiredBody,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          height: 1.4,
          color: colors.textSecondary,
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('btn_account_required_cancel'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(s.cancel),
        ),
        FilledButton(
          key: const ValueKey('btn_account_required_signin'),
          onPressed: () => Navigator.of(ctx).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(s.accountRequiredCta),
        ),
      ],
    ),
  );
  if (goSignIn == true) {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    }
    await appState.signOut();
  }
  return false;
}

enum _PaywallPlan { allAccess, singleItem }

/// Full-screen BrushHaven PRO Plans Wall (€4.00/mo PRO Monthly, excl. Story Packs)
/// with optional single-item option (€0.10 forever / €0.25/mo tools) and X close.
class BrushHavenPaywallScreen extends StatefulWidget {
  const BrushHavenPaywallScreen({
    super.key,
    required this.colors,
    required this.appState,
    required this.itemTitle,
    required this.itemSubtitle,
    required this.itemIcon,
    required this.singlePriceLabel,
    required this.onPurchaseSingle,
    required this.onUnlocked,
    this.previewWidget,
    this.onAddToLibraryOnly,
    this.showSingleItem = true,
  });

  final ArtDeskColors colors;
  final AppStateController appState;
  final String itemTitle;
  final String itemSubtitle;
  final IconData itemIcon;
  final String singlePriceLabel;
  final Future<void> Function() onPurchaseSingle;
  final VoidCallback onUnlocked;
  final Widget? previewWidget;
  final Future<void> Function()? onAddToLibraryOnly;
  final bool showSingleItem;
  bool get isPermanentItem => previewWidget != null;

  @override
  State<BrushHavenPaywallScreen> createState() =>
      _BrushHavenPaywallScreenState();
}

class _BrushHavenPaywallScreenState extends State<BrushHavenPaywallScreen> {
  _PaywallPlan _selectedPlan = _PaywallPlan.allAccess;
  late bool _autoRenew = widget.appState.autoRenewSubscription;
  bool _busy = false;

  Future<void> _submitPurchase() async {
    if (_busy) return;
    final allowed = await ensureAccountForPurchase(
      context: context,
      appState: widget.appState,
      colors: widget.colors,
    );
    if (!allowed || !mounted) return;
    setState(() => _busy = true);
    if (_selectedPlan == _PaywallPlan.allAccess || !widget.showSingleItem) {
      await widget.appState.activateMonthlySubscription(autoRenew: _autoRenew);
    } else {
      await widget.onPurchaseSingle();
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    widget.onUnlocked();
  }

  Future<void> _handleAddToLibraryOnly() async {
    if (_busy || widget.onAddToLibraryOnly == null) return;
    final allowed = await ensureAccountForPurchase(
      context: context,
      appState: widget.appState,
      colors: widget.colors,
    );
    if (!allowed || !mounted) return;
    setState(() => _busy = true);
    await widget.onAddToLibraryOnly!();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _handleRestore() {
    final hasSub = widget.appState.hasMonthlySubscription;
    final pageCount = widget.appState.purchasedPageIds.length;
    final featCount = widget.appState.purchasedFeatureIds.length;
    final msg = hasSub
        ? 'BrushHaven PRO Monthly (€4.00/mo) is active!'
        : (pageCount + featCount) > 0
            ? 'Restored $pageCount page(s) and $featCount studio item(s).'
            : 'No previous monthly plans found on this account.';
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
    final skyTop = colors.isDark
        ? Color.lerp(colors.background, colors.accent, 0.24)!
        : Color.lerp(const Color(0xFFFFFFFF), colors.accent, 0.26)!;
    final ctaBg = colors.isDark ? Colors.white : const Color(0xFF0A0A0D);
    final ctaFg = colors.isDark ? const Color(0xFF0A0A0D) : Colors.white;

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
                      key: const ValueKey('btn_paywall_close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 24,
                        color: colors.textSecondary,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('btn_paywall_restore'),
                      onPressed: _handleRestore,
                      child: Text(
                        'Restore',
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
                      // BrushHaven PRO Title
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'BrushHaven ',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.8,
                                color: colors.textPrimary,
                              ),
                            ),
                            TextSpan(
                              text: 'PRO',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                                color: colors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Access Store pics, stickers, cards & tools (Story Packs €1.00 sep.)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Collage slightly snugger so both plans stay above the fold
                      SizedBox(
                        height: 152,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 196,
                              height: 156,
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
                              offset: const Offset(-78, 10),
                              child: Transform.rotate(
                                angle: -0.14,
                                child: Image.asset(
                                  'assets/stickers/christmas_colored/tree.png',
                                  width: 84,
                                  height: 84,
                                  cacheWidth: 220,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(76, 8),
                              child: Transform.rotate(
                                angle: 0.14,
                                child: Image.asset(
                                  'assets/stickers/christmas_colored/cocoa_mug.png',
                                  width: 78,
                                  height: 78,
                                  cacheWidth: 220,
                                ),
                              ),
                            ),
                            if (widget.previewWidget != null)
                              Container(
                                width: 124,
                                height: 156,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: colors.border,
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.12),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: widget.previewWidget!,
                                ),
                              )
                            else
                              Image.asset(
                                'assets/stickers/christmas_colored/santa.png',
                                width: 146,
                                height: 146,
                                cacheWidth: 320,
                              ),
                            Positioned(
                              right: 26,
                              bottom: 4,
                              child: Image.asset(
                                'assets/stickers/christmas_colored/jingle_bell.png',
                                width: 52,
                                height: 52,
                                cacheWidth: 160,
                              ),
                            ),
                            if (widget.previewWidget == null)
                              Positioned(
                                bottom: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(color: colors.border),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colors.shadow,
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        widget.itemIcon,
                                        size: 14,
                                        color: colors.accent,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        widget.itemTitle,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        widget.showSingleItem
                            ? 'Unlock Store features for €4.00/mo, or pick only ${widget.itemTitle} for ${widget.singlePriceLabel}'
                            : 'Unlock Store pics, cards, stickers & all tools for €4.00/mo (excl. €1.00 Story Packs)',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Speech-bubble highlight banner pointing to PRO Monthly
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Text(
                              'Full studio freedom • Cancel anytime 👋',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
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

                      // Plan 1: Monthly Subscription (€4.00/mo, excludes Story Packs)
                      _PaywallPlanCard(
                        key: const ValueKey('plan_pro_monthly'),
                        title: 'BrushHaven PRO Monthly',
                        subtitle:
                            'Store pics, cards, stickers & tools • Excl. €1.00 Story Packs',
                        priceText: '€4.00/mo',
                        selected: _selectedPlan == _PaywallPlan.allAccess ||
                            !widget.showSingleItem,
                        colors: colors,
                        highlightSubtitle: true,
                        onTap: () => setState(
                          () => _selectedPlan = _PaywallPlan.allAccess,
                        ),
                      ),
                      if (_selectedPlan == _PaywallPlan.allAccess ||
                          !widget.showSingleItem)
                        InkWell(
                          key: const ValueKey('switch_paywall_auto_renew'),
                          borderRadius: BorderRadius.circular(10),
                          onTap: () =>
                              setState(() => _autoRenew = !_autoRenew),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 5, 6, 2),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.autorenew_rounded,
                                  size: 14,
                                  color: colors.accent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _autoRenew
                                        ? 'Auto-Renew ON • Renews monthly (€4.00/mo)'
                                        : 'Auto-Renew OFF • Uncolored items re-lock after 30d',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  _autoRenew
                                      ? Icons.toggle_on_rounded
                                      : Icons.toggle_off_rounded,
                                  size: 28,
                                  color: _autoRenew
                                      ? colors.accent
                                      : colors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (widget.showSingleItem) ...[
                        const SizedBox(height: 8),

                        // Plan 2: Single Item Only (€0.10 Forever for Pages / €0.25/mo Monthly for Tools)
                        _PaywallPlanCard(
                          key: const ValueKey('plan_single_item'),
                          title: 'Only: ${widget.itemTitle}',
                          subtitle: widget.isPermanentItem
                              ? 'Keep forever in your Gallery Library'
                              : 'Monthly tool access (resets each month)',
                          priceText: widget.singlePriceLabel,
                          selected: _selectedPlan == _PaywallPlan.singleItem,
                          colors: colors,
                          highlightSubtitle: false,
                          onTap: () => setState(
                            () => _selectedPlan = _PaywallPlan.singleItem,
                          ),
                        ),
                      ],

                      if (widget.onAddToLibraryOnly != null) ...[
                        const SizedBox(height: 6),
                        TextButton.icon(
                          key: const ValueKey('btn_purchase_add_library'),
                          onPressed: _busy ? null : _handleAddToLibraryOnly,
                          icon: Icon(
                            Icons.library_add_check_rounded,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                          label: Text(
                            'Add single item to My Library only (${widget.singlePriceLabel})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom Pinned Trust Line + Rounded Black Pill CTA + Legal Footer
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
                                  AppStrings.current.guestProBlockedHint,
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
                            (_selectedPlan == _PaywallPlan.allAccess ||
                                    !widget.showSingleItem)
                                ? 'Colored pics stay forever • Excl. €1.00 Story Packs'
                                : widget.isPermanentItem
                                    ? 'Unlocks "${widget.itemTitle}" forever'
                                    : 'Unlocks "${widget.itemTitle}" for 1 month',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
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
                      height: 54,
                      child: FilledButton(
                        key: const ValueKey('btn_paywall_continue'),
                        onPressed: _busy ? null : _submitPurchase,
                        style: FilledButton.styleFrom(
                          backgroundColor: ctaBg,
                          foregroundColor: ctaFg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: Text(
                          (_selectedPlan == _PaywallPlan.allAccess ||
                                  !widget.showSingleItem)
                              ? 'Start BrushHaven PRO • €4.00/mo'
                              : 'Unlock This Item • ${widget.singlePriceLabel}',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'PRO €4.00/mo covers Store pics, cards & tools (Story Packs sold sep. €1.00) • Single pics €0.10 • Tools €0.25/mo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.textSecondary,
                        height: 1.3,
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

class _PaywallPlanCard extends StatelessWidget {
  const _PaywallPlanCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.selected,
    required this.colors,
    required this.highlightSubtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String priceText;
  final bool selected;
  final ArtDeskColors colors;
  final bool highlightSubtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? colors.accent.withValues(alpha: colors.isDark ? 0.14 : 0.05)
          : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? colors.accent : colors.border,
          width: selected ? 2.0 : 1.1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 23,
                color: selected ? colors.accent : colors.border,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected && highlightSubtitle
                            ? colors.accent
                            : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                priceText,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: colors.textPrimary,
                ),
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

/// Opens the standalone Monthly Plans Wall (shows €4.00/mo PRO Monthly + X to return Home).
Future<void> showMonthlyPlansWall({
  required BuildContext context,
  required AppThemeColors colors,
  required AppStateController appState,
  VoidCallback? onUnlocked,
}) async {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => BrushHavenPaywallScreen(
        colors: colors,
        appState: appState,
        itemTitle: 'Studio Membership',
        itemSubtitle: 'Store pics, cards, stickers & tools',
        itemIcon: Icons.workspace_premium_rounded,
        singlePriceLabel: '€4.00/mo',
        showSingleItem: false,
        onPurchaseSingle: () async {},
        onUnlocked: onUnlocked ?? () {},
      ),
    ),
  );
}

/// Launches the full-screen BrushHaven PRO paywall for a Brush or Studio Feature (€0.25/mo),
/// or Monthly All-Access (€4.00/mo).
Future<void> showStudioUnlockSheet({
  required BuildContext context,
  required AppThemeColors colors,
  required AppStateController appState,
  required String title,
  required String subtitle,
  required IconData icon,
  required String singleItemKeySuffix,
  String priceLabel = '€0.25/mo',
  Widget? previewWidget,
  Future<void> Function()? onAddToLibraryOnly,
  required Future<void> Function() onPurchaseSingle,
  required VoidCallback onUnlocked,
}) async {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => BrushHavenPaywallScreen(
        colors: colors,
        appState: appState,
        itemTitle: title,
        itemSubtitle: subtitle,
        itemIcon: icon,
        singlePriceLabel: priceLabel,
        previewWidget: previewWidget,
        onAddToLibraryOnly: onAddToLibraryOnly,
        onPurchaseSingle: onPurchaseSingle,
        onUnlocked: onUnlocked,
      ),
    ),
  );
}

/// In-tab locked studio preview card (Mix, Gradient, Texture) opening BrushHaven PRO paywall.
class LockedStudioFeatureCard extends StatelessWidget {
  const LockedStudioFeatureCard({
    super.key,
    required this.feature,
    required this.colors,
    required this.appState,
  });

  final StudioFeature feature;
  final ArtDeskColors colors;
  final AppStateController appState;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('locked_feature_${feature.name}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.accent.withValues(alpha: 0.14),
            colors.surfaceMuted,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.accent.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/stickers/christmas_colored/tree.png',
                width: 44,
                height: 44,
                cacheWidth: 140,
              ),
              const SizedBox(width: 8),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Icon(feature.icon, size: 24, color: colors.accent),
              ),
              const SizedBox(width: 8),
              Image.asset(
                'assets/stickers/christmas_colored/cocoa_mug.png',
                width: 44,
                height: 44,
                cacheWidth: 140,
              ),
            ],
          ),
          const SizedBox(height: 10),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${feature.label} • ',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: 'PRO',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: colors.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            feature.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              key: ValueKey('btn_open_paywall_${feature.name}'),
              onPressed: () => showStudioUnlockSheet(
                context: context,
                colors: colors,
                appState: appState,
                title: feature.label,
                subtitle: feature.subtitle,
                icon: feature.icon,
                singleItemKeySuffix: feature.storageKey,
                priceLabel: StudioFeature.priceLabel,
                onPurchaseSingle: () =>
                    appState.purchaseStudioFeature(feature),
                onUnlocked: () {},
              ),
              style: FilledButton.styleFrom(
                backgroundColor:
                    colors.isDark ? Colors.white : const Color(0xFF0A0A0D),
                foregroundColor:
                    colors.isDark ? const Color(0xFF0A0A0D) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                'Unlock • ${StudioFeature.priceLabel} or €4.00/mo PRO',
                style:
                    const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
