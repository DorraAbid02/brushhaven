import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../engine/canvas_controller.dart';
import '../models/coloring_models.dart';
import 'swatch_preview.dart';

class ToolboxDock extends StatefulWidget {
  const ToolboxDock({
    super.key,
    required this.controller,
    required this.onOpenSwatches,
  });

  final ColoringCanvasController controller;
  final VoidCallback onOpenSwatches;

  @override
  State<ToolboxDock> createState() => _ToolboxDockState();
}

class _ToolboxDockState extends State<ToolboxDock> {
  bool _showTipPanel = false;
  static const List<double> _anglePresets = [0, 45, 90, 135];

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final tools = BrushTool.forCategory(controller.selectedCategory);
    final isPointTool = controller.selectedTool.isPointTool;

    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Expandable Tip Shape & Angle panel
              if (_showTipPanel)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tip Shape selector
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: BrushTipShape.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (context, index) {
                            final tip = BrushTipShape.values[index];
                            final selected = tip == controller.tipShape;
                            return ChoiceChip(
                              selected: selected,
                              showCheckmark: false,
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              avatar: Transform.rotate(
                                angle: controller.brushAngleDeg *
                                    (math.pi / 180.0),
                                child: Icon(
                                  tip.icon,
                                  size: 15,
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                ),
                              ),
                              label: Text(
                                tip.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF334155),
                                ),
                              ),
                              selectedColor: const Color(0xFF2563EB),
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFFE2E8F0),
                              ),
                              onSelected: (_) => controller.setTipShape(tip),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Angle Slider + quick presets
                      Row(
                        children: [
                          const Text(
                            'Angle',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF475569),
                            ),
                          ),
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
                                value: controller.brushAngleDeg,
                                min: 0,
                                max: 180,
                                onChanged: controller.setBrushAngle,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '${controller.brushAngleDeg.round()}°',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ..._anglePresets.map((deg) {
                            final active =
                                (controller.brushAngleDeg - deg).abs() < 3;
                            return Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: GestureDetector(
                                onTap: () => controller.setBrushAngle(deg),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? const Color(0xFF2563EB)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: active
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Text(
                                    '${deg.round()}°',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? Colors.white
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),

              // Row 1: Swatches Hub button + Size & Opacity sliders + Tip & Angle button
              Row(
                children: [
                  // Prominent "Swatches" Button
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: widget.onOpenSwatches,
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SwatchPreviewTile(
                            swatch: controller.selectedSwatch,
                            size: 34,
                            borderRadius: 10,
                          ),
                          const SizedBox(width: 7),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Swatches',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 60),
                                child: Text(
                                  controller.selectedSwatch.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF64748B),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.expand_less_rounded,
                            size: 16,
                            color: Color(0xFF475569),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Size & Opacity Sliders
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CompactSliderRow(
                          label: 'Size',
                          valueText: isPointTool
                              ? '--'
                              : '${controller.brushSize.round()}px',
                          value: controller.brushSize,
                          min: 2,
                          max: 64,
                          enabled: !isPointTool,
                          onChanged: controller.setBrushSize,
                        ),
                        const SizedBox(height: 2),
                        _CompactSliderRow(
                          label: 'Opacity',
                          valueText:
                              '${(controller.brushOpacity * 100).round()}%',
                          value: controller.brushOpacity,
                          min: 0.1,
                          max: 1.0,
                          enabled:
                              controller.selectedTool != BrushTool.eyedropper,
                          onChanged: controller.setBrushOpacity,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Tip Shape & Angle Toggle Button
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _showTipPanel = !_showTipPanel),
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: _showTipPanel ||
                                controller.tipShape != BrushTipShape.round
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _showTipPanel ||
                                  controller.tipShape != BrushTipShape.round
                              ? const Color(0xFF2563EB)
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Transform.rotate(
                            angle:
                                controller.brushAngleDeg * (math.pi / 180.0),
                            child: Icon(
                              controller.tipShape.icon,
                              size: 18,
                              color: _showTipPanel ||
                                      controller.tipShape != BrushTipShape.round
                                  ? const Color(0xFF1D4ED8)
                                  : const Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tip ${controller.brushAngleDeg.round()}°',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _showTipPanel ||
                                      controller.tipShape != BrushTipShape.round
                                  ? const Color(0xFF1D4ED8)
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Row 2: Categorized Brush Tabs (now 9 categories incl. Markers & Blending)
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: BrushCategory.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final cat = BrushCategory.values[index];
                    final selected = cat == controller.selectedCategory;
                    return ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      avatar: Icon(
                        cat.icon,
                        size: 15,
                        color:
                            selected ? Colors.white : const Color(0xFF475569),
                      ),
                      label: Text(
                        cat.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color:
                              selected ? Colors.white : const Color(0xFF334155),
                        ),
                      ),
                      selectedColor: const Color(0xFF2563EB),
                      backgroundColor: const Color(0xFFF1F5F9),
                      side: BorderSide.none,
                      onSelected: (_) => controller.selectCategory(cat),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Row 3: Large Touch-Friendly Tools in Selected Category
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: tools.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final tool = tools[index];
                    final selected = tool == controller.selectedTool;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => controller.selectTool(tool),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        constraints: const BoxConstraints(minWidth: 78),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFEFF6FF)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFE2E8F0),
                            width: selected ? 2 : 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tool.icon,
                              size: 20,
                              color: selected
                                  ? const Color(0xFF1D4ED8)
                                  : const Color(0xFF475569),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tool.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected
                                    ? const Color(0xFF1D4ED8)
                                    : const Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactSliderRow extends StatelessWidget {
  const _CompactSliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 25,
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color:
                    enabled ? const Color(0xFF475569) : const Color(0xFF94A3B8),
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF2563EB),
                inactiveTrackColor: const Color(0xFFE2E8F0),
                thumbColor: const Color(0xFF2563EB),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: enabled ? onChanged : null,
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              valueText,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color:
                    enabled ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
