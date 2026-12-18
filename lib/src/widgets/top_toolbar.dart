import 'package:material_ui/material_ui.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../theme/art_desk_theme.dart';

class TopToolbar extends StatelessWidget {
  const TopToolbar({
    super.key,
    required this.controller,
    required this.transformationController,
    required this.onOpenPagePicker,
    required this.deskColors,
    required this.mode,
    required this.onModeChanged,
    required this.onHideUi,
    this.onBack,
    this.onSaveToGallery,
  });

  final ColoringCanvasController controller;
  final TransformationController transformationController;
  final VoidCallback onOpenPagePicker;
  final ArtDeskColors deskColors;
  final WorkspaceMode mode;
  final ValueChanged<WorkspaceMode> onModeChanged;
  final VoidCallback onHideUi;
  final VoidCallback? onBack;
  final VoidCallback? onSaveToGallery;

  Future<void> _confirmClear(BuildContext context) async {
    if (!controller.confirmClear) {
      controller.clearCurrentPage();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.current.clearPageTitle),
        content: Text(AppStrings.current.clearPageBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.current.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: Text(AppStrings.current.clearPageBtn),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      controller.clearCurrentPage();
    }
  }

  void _stepZoom(BuildContext context, double factor) {
    final m = transformationController.value.clone();
    final currentScale = m.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(0.85, 20.0);
    final applied = targetScale / currentScale;
    if ((applied - 1.0).abs() < 0.005) return;

    final width = MediaQuery.of(context).size.width;
    final focalX = width * 0.5;
    const focalY = 260.0;

    final next = Matrix4.identity()
      ..translateByDouble(focalX, focalY, 0, 1)
      ..scaleByDouble(applied, applied, 1, 1)
      ..translateByDouble(-focalX, -focalY, 0, 1)
      ..multiply(m);

    if ((targetScale - 1.0).abs() < 0.08 && factor < 1.0) {
      transformationController.value = Matrix4.identity();
    } else {
      transformationController.value = next;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = deskColors;

    return Material(
      color: colors.surface,
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Row(
            children: [
              // Left cluster: Back, divider, Undo, Redo (extra separation prevents Undo mistaps)
              if (onBack != null) ...[
                _TopIconButton(
                  key: const ValueKey('btn_studio_back'),
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Leave Studio',
                  enabled: true,
                  colors: colors,
                  onTap: onBack!,
                ),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: colors.border,
                ),
              ],
              _TopIconButton(
                icon: Icons.undo_rounded,
                tooltip: 'Undo',
                enabled: controller.canUndo,
                colors: colors,
                onTap: controller.undo,
              ),
              _TopIconButton(
                icon: Icons.redo_rounded,
                tooltip: 'Redo',
                enabled: controller.canRedo,
                colors: colors,
                onTap: controller.redo,
              ),

              // Center: Easy | Studio segmented pill
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _ModeSegmentedPill(
                      mode: mode,
                      colors: colors,
                      onChanged: onModeChanged,
                    ),
                  ),
                ),
              ),

              // Right cluster: Hide UI, Save / Export, More
              _TopIconButton(
                icon: Icons.visibility_off_rounded,
                tooltip: 'Hide UI (Full Canvas)',
                enabled: true,
                colors: colors,
                onTap: onHideUi,
              ),
              if (onSaveToGallery != null)
                _TopIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'Save / Export',
                  enabled: true,
                  highlighted: true,
                  colors: colors,
                  onTap: onSaveToGallery!,
                ),
              PopupMenuButton<String>(
                tooltip: 'More canvas options',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 34),
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 19,
                  color: colors.textPrimary,
                ),
                color: colors.surface,
                onSelected: (value) {
                  switch (value) {
                    case 'pages':
                      onOpenPagePicker();
                    case 'zoom_in':
                      _stepZoom(context, 1.3);
                    case 'zoom_out':
                      _stepZoom(context, 0.77);
                    case 'reset_zoom':
                      transformationController.value = Matrix4.identity();
                    case 'clear':
                      _confirmClear(context);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'pages',
                    child: _MenuRow(
                      icon: Icons.menu_book_rounded,
                      label: 'Switch Page (${controller.currentPage.title})',
                      colors: colors,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'zoom_in',
                    child: _MenuRow(
                      icon: Icons.zoom_in_rounded,
                      label: 'Zoom In',
                      colors: colors,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'zoom_out',
                    child: _MenuRow(
                      icon: Icons.zoom_out_rounded,
                      label: 'Zoom Out',
                      colors: colors,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reset_zoom',
                    child: _MenuRow(
                      icon: Icons.fit_screen_rounded,
                      label: 'Reset Zoom',
                      colors: colors,
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppStrings.current.clearPageBtn,
                          style: const TextStyle(
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.colors,
  });

  final IconData icon;
  final String label;
  final ArtDeskColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.textPrimary),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeSegmentedPill extends StatelessWidget {
  const _ModeSegmentedPill({
    required this.mode,
    required this.colors,
    required this.onChanged,
  });

  final WorkspaceMode mode;
  final ArtDeskColors colors;
  final ValueChanged<WorkspaceMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in WorkspaceMode.values)
            GestureDetector(
              key: ValueKey('mode_pill_${item.name}'),
              onTap: () => onChanged(item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: mode == item ? colors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: mode == item
                      ? [
                          BoxShadow(
                            color: colors.accent.withValues(alpha: 0.28),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  item == WorkspaceMode.easy
                      ? AppStrings.current.easyModeShort
                      : AppStrings.current.studioModeShort,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: mode == item ? Colors.white : colors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.colors,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final bool highlighted;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = !enabled
        ? colors.textSecondary.withValues(alpha: 0.35)
        : (highlighted ? colors.accent : colors.textPrimary);

    return IconButton(
      tooltip: tooltip,
      onPressed: enabled ? onTap : null,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 34),
      padding: EdgeInsets.zero,
      icon: Icon(icon, size: 19, color: fgColor),
    );
  }
}
