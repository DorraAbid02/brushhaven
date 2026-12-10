import 'package:material_ui/material_ui.dart';
import '../engine/app_state_controller.dart';
import '../models/app_models.dart';
import '../theme/art_desk_theme.dart';
import '../widgets/brush_haven_logo.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class AccountSettingsTab extends StatelessWidget {
  const AccountSettingsTab({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
  });

  final AppStateController appState;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;

  void _openEditProfile(BuildContext context) {
    final user = appState.currentUser;
    if (user == null) return;
    final colors = themeController.colors;

    final nameCtrl = TextEditingController(text: user.name);
    final bioCtrl = TextEditingController(text: user.bio);
    int colorIdx = UserAccount.avatarColors
        .indexWhere((c) => c.toARGB32() == user.avatarColorValue);
    if (colorIdx < 0) colorIdx = 0;
    int iconIdx = user.avatarIconIndex;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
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
                const Text(
                  'Edit Profile',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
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
                  onPressed: () {
                    appState.updateProfile(
                      name: nameCtrl.text,
                      bio: bioCtrl.text,
                      avatarColorValue:
                          UserAccount.avatarColors[colorIdx].toARGB32(),
                      avatarIconIndex: iconIdx,
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset saved progress?'),
        content: const Text(
          'This removes saved gallery artworks, streaks, event milestones, and resets settings to defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Reset'),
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        AtelierHeaderBar(
          appState: appState,
          themeController: themeController,
          atmosphere: atmosphere,
          sectionTitle: 'Account',
        ),
        const SizedBox(height: 12),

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
                                user?.isGuest == true ? 'Guest' : 'Member',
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
                    _StatCell(
                      value: '${appState.gallery.length}',
                      label: 'Artworks',
                      colors: colors,
                    ),
                    _StatCell(
                      value: '${appState.streakCount}',
                      label: 'Day Streak',
                      colors: colors,
                    ),
                    _StatCell(
                      value: '${appState.joinedEvents.length}',
                      label: 'Events',
                      colors: colors,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openEditProfile(context),
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit Profile'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: appState.signOut,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(
                        user?.isGuest == true ? 'Sign In / Up' : 'Sign Out',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        Text(
          'BrushHaven Studio Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),

        // Settings Card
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
                const Text(
                  'Surface Theme',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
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

                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        atmosphere.season.icon,
                        size: 20,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              atmosphere.editionBadgeText,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              'Seasonal atmosphere & palette sync automatically with the calendar.',
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 24),

                const Text(
                  'Workspace Mode',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<WorkspaceMode>(
                    segments: WorkspaceMode.values
                        .map(
                          (m) => ButtonSegment<WorkspaceMode>(
                            value: m,
                            label: Text(
                              m == WorkspaceMode.easy
                                  ? 'Easy (Kids & Relax)'
                                  : 'Studio (Pro Controls)',
                              style: const TextStyle(fontSize: 11.5),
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

                const Divider(height: 24),

                const Text(
                  'Paper Texture Overlay',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<PaperTextureKind>(
                    segments: PaperTextureKind.values
                        .map(
                          (tex) => ButtonSegment<PaperTextureKind>(
                            value: tex,
                            label: Text(
                              tex.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        )
                        .toList(),
                    selected: {settings.paperTexture},
                    onSelectionChanged: (s) => appState.updateSettings(
                      settings.copyWith(paperTexture: s.first),
                    ),
                  ),
                ),

                const Divider(height: 24),

                const Text(
                  'Canvas Paper Tone',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SegmentedButton<PaperTone>(
                  segments: PaperTone.values
                      .map(
                        (tone) => ButtonSegment<PaperTone>(
                          value: tone,
                          label: Text(
                            tone.label,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ),
                      )
                      .toList(),
                  selected: {settings.paperTone},
                  onSelectionChanged: (s) => appState.updateSettings(
                    settings.copyWith(paperTone: s.first),
                  ),
                ),

                const Divider(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Default Brush Size',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    Text('${settings.defaultBrushSize.round()} px'),
                  ],
                ),
                Slider(
                  value: settings.defaultBrushSize,
                  min: 4,
                  max: 48,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(defaultBrushSize: v),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Default Opacity',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    Text('${(settings.defaultOpacity * 100).round()}%'),
                  ],
                ),
                Slider(
                  value: settings.defaultOpacity,
                  min: 0.2,
                  max: 1.0,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(defaultOpacity: v),
                  ),
                ),

                const Divider(height: 16),

                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Canvas Gesture Shortcuts',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    '2-finger tap Undo, 3-finger Redo & hold-to-eyedrop',
                  ),
                  value: settings.gestureShortcuts,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(gestureShortcuts: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Right-Edge Sliders (Left-Handed)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Place Size & Opacity sliders on the right edge',
                  ),
                  value: settings.slidersOnRight,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(slidersOnRight: v),
                  ),
                ),

                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Haptic Feedback',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Gentle touch feedback on fills & undo'),
                  value: settings.hapticFeedback,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(hapticFeedback: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Confirm Before Clearing Page',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  value: settings.confirmClear,
                  onChanged: (v) => appState.updateSettings(
                    settings.copyWith(confirmClear: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Daily Challenge Reminders',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
                    label: const Text('Reset Saved Progress & Settings'),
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
