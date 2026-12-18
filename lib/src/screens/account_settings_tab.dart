import 'package:material_ui/material_ui.dart';
import '../engine/app_state_controller.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import '../widgets/brush_haven_logo.dart';
import '../widgets/workspace/atelier_header_bar.dart';
import '../widgets/workspace/pro_unlock_sheet.dart';

class AccountSettingsTab extends StatelessWidget {
  const AccountSettingsTab({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
    this.scrollController,
  });

  final AppStateController appState;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final ScrollController? scrollController;

  void _openEditProfile(BuildContext context) {
    final user = appState.currentUser;
    if (user == null) return;
    final colors = themeController.colors;

    final nameCtrl = TextEditingController(text: user.name);
    final bioCtrl = TextEditingController(text: user.bio);
    final passCtrl = TextEditingController();
    int colorIdx = UserAccount.avatarColors
        .indexWhere((c) => c.toARGB32() == user.avatarColorValue);
    if (colorIdx < 0) colorIdx = 0;
    int iconIdx = user.avatarIconIndex;
    bool obscurePass = true;
    String? passError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.current.editProfileTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Display Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bioCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Artist Bio',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                if (!user.isGuest) ...[
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('input_edit_profile_password'),
                    controller: passCtrl,
                    obscureText: obscurePass,
                    decoration: InputDecoration(
                      labelText: '${AppStrings.current.password} (optional)',
                      hintText: 'Leave blank to keep current password',
                      errorText: passError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePass
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                        ),
                        onPressed: () =>
                            setModalState(() => obscurePass = !obscurePass),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(UserAccount.avatarColors.length, (i) {
                    final c = UserAccount.avatarColors[i];
                    final sel = i == colorIdx;
                    return GestureDetector(
                      onTap: () => setModalState(() => colorIdx = i),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: sel ? Colors.black : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(UserAccount.avatarIcons.length, (i) {
                    final ic = UserAccount.avatarIcons[i];
                    final sel = i == iconIdx;
                    return GestureDetector(
                      onTap: () => setModalState(() => iconIdx = i),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: sel
                              ? UserAccount.avatarColors[colorIdx]
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          ic,
                          color: sel ? Colors.white : const Color(0xFF475569),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  key: const ValueKey('btn_edit_profile_save'),
                  onPressed: () {
                    final rawPass = passCtrl.text.trim();
                    if (!user.isGuest && rawPass.isNotEmpty && rawPass.length < 4) {
                      setModalState(
                        () => passError = AppStrings.current.errPasswordShort,
                      );
                      return;
                    }
                    appState.updateProfile(
                      name: nameCtrl.text,
                      bio: bioCtrl.text,
                      avatarColorValue:
                          UserAccount.avatarColors[colorIdx].toARGB32(),
                      avatarIconIndex: iconIdx,
                      newPassword: rawPass.isEmpty ? null : rawPass,
                    );
                    Navigator.pop(ctx);
                  },
                  child: Text(AppStrings.current.saveChanges),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final s = AppStrings.current;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.resetDialogTitle),
        content: Text(s.resetDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: Text(s.reset),
          ),
        ],
      ),
    );
    if (ok == true) {
      await appState.resetAllProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final settings = appState.settings;
    final colors = themeController.colors;
    final accent = colors.accent;
    final str = AppStrings.current;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        AtelierHeaderBar(
          appState: appState,
          themeController: themeController,
          atmosphere: atmosphere,
          sectionTitle: str.accountTitle,
        ),
        const SizedBox(height: 14),

        // Profile Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: user?.avatarColor ?? accent,
                    child: Icon(
                      user?.avatarIcon ?? Icons.palette_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user?.name ?? 'Artist',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                user?.isGuest == true
                                    ? str.guestBadge
                                    : str.memberBadge,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.bio ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Stats Strip
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: _StatCell(
                        value: '${appState.gallery.length}',
                        label: str.statArtworks,
                        colors: colors,
                      ),
                    ),
                    Expanded(
                      child: _StatCell(
                        value: '${appState.streakCount}',
                        label: str.statStreak,
                        colors: colors,
                      ),
                    ),
                    Expanded(
                      child: _StatCell(
                        value:
                            '${appState.gallery.where((g) => g.isFavorite).length}',
                        label: str.statFavorites,
                        colors: colors,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('btn_settings_edit_profile'),
                      onPressed: () => _openEditProfile(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 17),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          str.editProfile,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: const ValueKey('btn_settings_account_auth'),
                      onPressed: appState.signOut,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: Icon(
                        user?.isGuest == true
                            ? Icons.login_rounded
                            : Icons.logout_rounded,
                        size: 17,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          user?.isGuest == true
                              ? str.signInOrUpShort
                              : str.signOut,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        Text(
          str.subscriptionAndReceiptTitle,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),

        _SubscriptionAndReceiptCard(
          colors: colors,
          settings: settings,
          appState: appState,
          str: str,
        ),

        const SizedBox(height: 18),
        Text(
          str.preferencesTitle,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),

        // Clean Preferences Card
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 16,
                      color: colors.accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        str.appLanguageTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  str.appLanguageSub,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  key: const ValueKey('settings_language_picker'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final lang in AppLanguage.values)
                      ChoiceChip(
                        key: ValueKey('settings_lang_${lang.code}'),
                        label: Text(lang.nativeName),
                        selected: settings.language == lang,
                        showCheckmark: false,
                        selectedColor: colors.accent,
                        backgroundColor: colors.surfaceMuted,
                        side: BorderSide(
                          color: settings.language == lang
                              ? colors.accent
                              : colors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: settings.language == lang
                              ? Colors.white
                              : colors.textPrimary,
                        ),
                        onSelected: (_) => appState.setAppLanguage(lang),
                      ),
                  ],
                ),
                const Divider(height: 22),
                Text(
                  str.surfaceThemeTitle,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final theme in SurfaceTheme.values)
                      ChoiceChip(
                        key: ValueKey('settings_surface_${theme.name}'),
                        avatar: Icon(
                          theme.icon,
                          size: 16,
                          color: settings.surfaceTheme == theme
                              ? Colors.white
                              : colors.accent,
                        ),
                        label: Text(theme.label),
                        selected: settings.surfaceTheme == theme,
                        showCheckmark: false,
                        selectedColor: colors.accent,
                        backgroundColor: colors.surfaceMuted,
                        side: BorderSide(
                          color: settings.surfaceTheme == theme
                              ? colors.accent
                              : colors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: settings.surfaceTheme == theme
                              ? Colors.white
                              : colors.textPrimary,
                        ),
                        onSelected: (_) {
                          themeController.setSurfaceTheme(theme);
                          appState.updateSettings(
                            settings.copyWith(surfaceTheme: theme),
                          );
                        },
                      ),
                  ],
                ),
                const Divider(height: 22),
                Text(
                  str.workspaceModeTitle,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<WorkspaceMode>(
                    segments: WorkspaceMode.values
                        .map(
                          (m) => ButtonSegment<WorkspaceMode>(
                            value: m,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                m == WorkspaceMode.easy
                                    ? str.easyModeLabel
                                    : str.studioModeLabel,
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    selected: {settings.workspaceMode},
                    onSelectionChanged: (s) => appState.updateSettings(
                      settings.copyWith(workspaceMode: s.first),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Collapsed Canvas & Advanced Settings
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: const ValueKey('tile_advanced_settings'),
              initiallyExpanded: false,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.border),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: colors.accent,
                ),
              ),
              title: Text(
                str.advancedSettingsTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              subtitle: Text(
                str.advancedSettingsSub,
                style: TextStyle(
                  fontSize: 11.5,
                  color: colors.textSecondary,
                ),
              ),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    str.paperTextureOverlay,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<PaperTextureKind>(
                    segments: PaperTextureKind.values
                        .map(
                          (tex) => ButtonSegment<PaperTextureKind>(
                            value: tex,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                tex.label,
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    selected: {settings.paperTexture},
                    onSelectionChanged: (s) {
                      final nextTex = s.first;
                      if (!appState.isPaperTextureUnlocked(nextTex)) {
                        showStudioUnlockSheet(
                          context: context,
                          colors: themeController.colors,
                          appState: appState,
                          title: StudioFeature.textures.label,
                          subtitle: StudioFeature.textures.subtitle,
                          icon: StudioFeature.textures.icon,
                          singleItemKeySuffix: StudioFeature.textures.storageKey,
                          onPurchaseSingle: () => appState.purchaseStudioFeature(
                            StudioFeature.textures,
                          ),
                          onUnlocked: () => appState.updateSettings(
                            settings.copyWith(paperTexture: nextTex),
                          ),
                        );
                        return;
                      }
                      appState.updateSettings(
                        settings.copyWith(paperTexture: nextTex),
                      );
                    },
                  ),
                ),

                const Divider(height: 22),

                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    str.canvasPaperTone,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<PaperTone>(
                    segments: PaperTone.values
                        .map(
                          (tone) => ButtonSegment<PaperTone>(
                            value: tone,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                tone.label,
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    selected: {settings.paperTone},
                    onSelectionChanged: (s) => appState.updateSettings(
                      settings.copyWith(paperTone: s.first),
                    ),
                  ),
                ),

                const Divider(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        str.defaultBrushSize,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${settings.defaultBrushSize.round()} px'),
                  ],
                ),
                Slider(
                  value: settings.defaultBrushSize.clamp(1.0, 48.0),
                  min: 1,
                  max: 48,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(defaultBrushSize: v),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        str.defaultOpacity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${(settings.defaultOpacity * 100).round()}%'),
                  ],
                ),
                Slider(
                  value: settings.defaultOpacity.clamp(0.1, 1.0),
                  min: 0.1,
                  max: 1.0,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(defaultOpacity: v),
                  ),
                ),

                const Divider(height: 16),

                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    str.canvasGestureShortcuts,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(str.gestureShortcutsSub),
                  value: settings.gestureShortcuts,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(gestureShortcuts: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    str.slidersOnRight,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(str.slidersOnRightSub),
                  value: settings.slidersOnRight,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(slidersOnRight: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    str.hapticFeedback,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(str.hapticFeedbackSub),
                  value: settings.hapticFeedback,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(hapticFeedback: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    str.confirmBeforeClear,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: settings.confirmClear,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(confirmClear: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    str.dailyReminders,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: settings.dailyReminders,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(dailyReminders: v),
                  ),
                ),

                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmReset(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                    ),
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: Text(str.resetProgressBtn),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              BrushHavenBadge(size: 40, borderColor: colors.border),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BrushHaven',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      'Version 1.0.0 • ${atmosphere.editionBadgeText}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    required this.colors,
  });

  final String value;
  final String label;
  final ArtDeskColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SubscriptionAndReceiptCard extends StatelessWidget {
  const _SubscriptionAndReceiptCard({
    required this.colors,
    required this.settings,
    required this.appState,
    required this.str,
  });

  final ArtDeskColors colors;
  final AppSettings settings;
  final AppStateController appState;
  final AppStrings str;

  @override
  Widget build(BuildContext context) {
    final monthlyItems = appState.activeMonthlyPurchases;
    final monthlyTotal = appState.activeMonthlyTotalEur;
    final permanentPages = appState.permanentlyUnlockedPaidPages;
    final ownedStoryPacks = appState.ownedStoryPacks;
    final isLifetimeVip = appState.isLifetimeProAccount;
    final hasPro = appState.hasMonthlySubscription;

    return Material(
      key: const ValueKey('section_settings_subscription'),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: hasPro
              ? colors.accent.withValues(alpha: 0.5)
              : colors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    size: 20,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              str.brushHavenPlan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: hasPro
                                  ? colors.accent
                                  : colors.surfaceMuted,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isLifetimeVip
                                  ? 'PRO LIFETIME'
                                  : hasPro
                                      ? str.proActiveBadge
                                      : str.standardBadge,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: hasPro
                                    ? Colors.white
                                    : colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        !appState.canMakePurchases
                            ? str.guestProBlockedHint
                            : isLifetimeVip
                                ? 'All packs, tools, Story Packs & future drops unlocked free forever'
                                : hasPro
                                    ? str.planActiveDesc
                                    : str.planStandardDesc,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (isLifetimeVip) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF059669).withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 17,
                      color: Color(0xFF059669),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lifetime VIP PRO • €0.00 Free Forever (Never Locks)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (!hasPro) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('btn_settings_subscribe_pro'),
                  onPressed: () async {
                    final allowed = await ensureAccountForPurchase(
                      context: context,
                      appState: appState,
                      colors: colors,
                    );
                    if (!allowed || !context.mounted) return;
                    await showMonthlyPlansWall(
                      context: context,
                      colors: colors,
                      appState: appState,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      appState.canMakePurchases
                          ? str.subscribeProBtn
                          : str.accountRequiredCta,
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ] else ...[
              const Divider(height: 20),
              SwitchListTile.adaptive(
                key: const ValueKey('switch_auto_renew_sub'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  str.autoRenewToggle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  str.autoRenewSub,
                  style: const TextStyle(fontSize: 11),
                ),
                value: settings.autoRenewSubscription,
                onChanged: (v) => appState.setAutoRenewSubscription(v),
              ),
            ],

            const SizedBox(height: 8),
            Container(
              key: const ValueKey('card_monthly_receipt'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 16,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          str.monthlyReceiptTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (monthlyItems.isEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            str.noMonthlyPurchases,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '€0.00/mo',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    )
                  else
                    for (final item in monthlyItems)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '€${item.costEur.toStringAsFixed(2)}/mo',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          str.monthlyTotalLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '€${monthlyTotal.toStringAsFixed(2)}/mo',
                        key: const ValueKey('text_settings_monthly_total'),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: colors.accent,
                        ),
                      ),
                    ],
                  ),
                  if (permanentPages.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 13,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${permanentPages.length} ${str.permanentlyOwnedArtworksSuffix}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (ownedStoryPacks.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.auto_stories_rounded,
                            size: 13,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${ownedStoryPacks.length} ${str.ownedStoryPacksLabel}: ${ownedStoryPacks.map((b) => b.title).join(', ')}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
