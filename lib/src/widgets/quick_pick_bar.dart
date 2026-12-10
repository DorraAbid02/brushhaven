import 'package:material_ui/material_ui.dart';
import '../engine/canvas_controller.dart';
import 'swatch_preview.dart';

/// Compact studio strip above the bottom dock providing:
/// 1) Inside Lines / Free Draw toggle
/// 2) 1-tap Quick-Pick swatches from the active palette
/// 3) Expandable Darken / Lighten (Shade & Tint) panel
class QuickPickBar extends StatefulWidget {
  const QuickPickBar({
    super.key,
    required this.controller,
  });

  final ColoringCanvasController controller;

  @override
  State<QuickPickBar> createState() => _QuickPickBarState();
}

class _QuickPickBarState extends State<QuickPickBar> {
  bool _showTonePanel = false;
  static const List<double> _tonePresets = [-0.45, -0.22, 0.0, 0.22, 0.45];

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final paletteSwatches = ctrl.activePalette.swatches;
    final tonePct = (ctrl.toneShift * 100).round();
    final hasToneShift = ctrl.toneShift.abs() >= 0.01;

    return Material(
      color: const Color(0xFFF8FAFC),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showTonePanel)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.dark_mode_rounded,
                          size: 16, color: Color(0xFF475569)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 8),
                            overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 14),
                          ),
                          child: Slider(
                            value: ctrl.toneShift,
                            min: -0.65,
                            max: 0.65,
                            onChanged: ctrl.setToneShift,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.light_mode_rounded,
                          size: 16, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => ctrl.setToneShift(0.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: hasToneShift
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            hasToneShift
                                ? (tonePct > 0 ? '+$tonePct%' : '$tonePct%')
                                : 'Base',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: hasToneShift
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _tonePresets.map((shift) {
                      final preview = ctrl.baseSwatch.shadedBy(shift);
                      final selected = (ctrl.toneShift - shift).abs() < 0.04;
                      final label = shift < 0
                          ? '${(shift * 100).round()}%'
                          : shift == 0
                              ? 'Base'
                              : '+${(shift * 100).round()}%';
                      return GestureDetector(
                        onTap: () => ctrl.setToneShift(shift),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SwatchPreviewTile(
                              swatch: preview,
                              size: 28,
                              isSelected: selected,
                              borderRadius: 9,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: selected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                // Inside Lines vs Free Draw Toggle
                Tooltip(
                  message: ctrl.stayInsideLines
                      ? 'Inside Lines: Strokes stay inside closed shapes'
                      : 'Free Draw: Strokes can cross outside lines',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: ctrl.toggleStayInsideLines,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: ctrl.stayInsideLines
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: ctrl.stayInsideLines
                              ? const Color(0xFF2563EB)
                              : const Color(0xFFF59E0B),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            ctrl.stayInsideLines
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            size: 14,
                            color: ctrl.stayInsideLines
                                ? Colors.white
                                : const Color(0xFFB45309),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            ctrl.stayInsideLines ? 'Inside' : 'Free',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: ctrl.stayInsideLines
                                  ? Colors.white
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Quick-Pick Swatches from the chosen palette
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: paletteSwatches.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final swatch = paletteSwatches[index];
                      final selected = ctrl.baseSwatch == swatch;
                      return GestureDetector(
                        onTap: () => ctrl.selectSwatch(swatch),
                        child: SwatchPreviewTile(
                          swatch: swatch,
                          size: 31,
                          isSelected: selected,
                          borderRadius: 9,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 6),

                // Darken / Lighten Tone Toggle
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _showTonePanel = !_showTonePanel),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: _showTonePanel || hasToneShift
                          ? const Color(0xFFEFF6FF)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _showTonePanel || hasToneShift
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.contrast_rounded,
                          size: 15,
                          color: _showTonePanel || hasToneShift
                              ? const Color(0xFF2563EB)
                              : const Color(0xFF475569),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          hasToneShift
                              ? (tonePct > 0 ? '+$tonePct%' : '$tonePct%')
                              : 'Tone',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _showTonePanel || hasToneShift
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF334155),
                          ),
                        ),
                      ],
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
