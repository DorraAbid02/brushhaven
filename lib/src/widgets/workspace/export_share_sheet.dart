import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../theme/art_desk_theme.dart';
import '../brush_haven_logo.dart';
import 'paper_and_effects_painter.dart';

/// Luxury-minimalist Save & Export / Share confirmation bottom sheet.
class ExportShareSheet extends StatelessWidget {
  const ExportShareSheet({
    super.key,
    required this.colors,
    required this.artworkTitle,
    required this.pngBytes,
    required this.paperLabel,
    required this.effectLabel,
    required this.isChallenge,
    required this.isProGated,
    required this.onUnlockAndSave,
    required this.onSaveConfirmed,
    this.isSticker = false,
    this.onSaveToPhoneGallery,
    this.onShareArtwork,
  });

  final AppThemeColors colors;
  final String artworkTitle;
  final Uint8List pngBytes;
  final String paperLabel;
  final String effectLabel;
  final bool isChallenge;
  final bool isProGated;
  final bool isSticker;
  final VoidCallback onUnlockAndSave;
  final VoidCallback onSaveConfirmed;
  final VoidCallback? onSaveToPhoneGallery;
  final VoidCallback? onShareArtwork;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: colors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          BrushHavenBadge(size: 22, borderColor: colors.border),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'BRUSHHAVEN • EXPORT & SHARE',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                color: colors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        artworkTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                height: 196,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isSticker)
                        const Positioned.fill(
                          child: CustomPaint(
                            painter: TransparencyCheckerboardPainter(
                              cellSize: 12,
                            ),
                          ),
                        ),
                      Image.memory(
                        pngBytes,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _MetaChip(
                  label: isSticker ? 'Transparent Chat Sticker PNG' : '1024 × 1280 PNG',
                  colors: colors,
                ),
                _MetaChip(label: 'Paper: $paperLabel', colors: colors),
                if (effectLabel != 'None')
                  _MetaChip(label: 'Finish: $effectLabel', colors: colors),
              ],
            ),
            const SizedBox(height: 16),
            if (isProGated) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: Color(0xFFF59E0B),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Paid outline (€0.10/mo): Unlock monthly to save to My Works, Phone Gallery & Sharing.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  onUnlockAndSave();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text(
                  'Unlock (€0.10/mo) & Save Artwork',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ] else ...[
              FilledButton.icon(
                key: const ValueKey('btn_export_save_app_gallery'),
                onPressed: () {
                  Navigator.pop(context);
                  onSaveConfirmed();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.bookmark_added_rounded),
                label: Text(
                  isChallenge
                      ? 'Save & Complete Daily Challenge'
                      : 'Save to My Works Gallery',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              if (onSaveToPhoneGallery != null || onShareArtwork != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (onSaveToPhoneGallery != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('btn_export_save_phone_gallery'),
                          onPressed: () {
                            Navigator.pop(context);
                            onSaveToPhoneGallery!();
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            side: BorderSide(color: colors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: Icon(
                            Icons.download_rounded,
                            size: 18,
                            color: colors.accent,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Phone Gallery',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (onSaveToPhoneGallery != null && onShareArtwork != null)
                      const SizedBox(width: 10),
                    if (onShareArtwork != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('btn_export_share_send'),
                          onPressed: () {
                            Navigator.pop(context);
                            onShareArtwork!();
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            side: BorderSide(color: colors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: Icon(
                            Icons.share_rounded,
                            size: 18,
                            color: colors.accent,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Send / Share',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, required this.colors});
  final String label;
  final AppThemeColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}
