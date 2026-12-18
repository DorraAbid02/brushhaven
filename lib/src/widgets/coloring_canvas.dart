import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../engine/brush_renderer.dart';
import '../engine/canvas_controller.dart';
import '../engine/texture_generator.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import 'workspace/paper_and_effects_painter.dart';

class ColoringCanvasView extends StatefulWidget {
  const ColoringCanvasView({
    super.key,
    required this.controller,
    required this.transformationController,
    this.deskColors,
  });

  final ColoringCanvasController controller;
  final TransformationController transformationController;
  final ArtDeskColors? deskColors;

  @override
  State<ColoringCanvasView> createState() => _ColoringCanvasViewState();
}

class _ColoringCanvasViewState extends State<ColoringCanvasView> {
  final GlobalKey _viewportKey = GlobalKey();
  final GlobalKey _paperKey = GlobalKey();

  final Map<int, Offset> _pointers = {};
  final Map<int, Offset> _pointerStartPositions = {};
  int? _strokePointerId;
  bool _suppressPaintUntilAllUp = false;
  bool _instantEyedropperActive = false;
  bool _isDraggingSticker = false;
  Offset _stickerDragOffset = Offset.zero;
  Offset? _downGlobalPos;
  double _maxPointerMove = 0;

  DateTime? _gestureStartTime;
  int _gestureMaxFingers = 0;
  bool _gestureExceededTapSlop = false;
  Timer? _holdTimer;
  Timer? _toastTimer;
  String? _gestureToast;

  Offset _pinchStartFocal = Offset.zero;
  double _pinchStartDistance = 1.0;
  Matrix4 _pinchStartMatrix = Matrix4.identity();

  double _lockedViewportWidth = -1;
  double _lockedViewportHeight = -1;
  Size? _lockedLogicalSize;
  Size? _lockedPaperSize;
  Offset? _lockedPaperOffset;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }

  void _showGestureToast(String message) {
    _toastTimer?.cancel();
    setState(() => _gestureToast = message);
    _toastTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted) {
        setState(() => _gestureToast = null);
      }
    });
  }

  Offset? _globalToLogicalCanvas(Offset globalPosition) {
    final box = _paperKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final logical = widget.controller.canvasLogicalSize;
    final local = box.globalToLocal(globalPosition);
    final sx = logical.width / box.size.width;
    final sy = logical.height / box.size.height;
    return Offset(local.dx * sx, local.dy * sy);
  }

  Offset _globalToViewport(Offset globalPosition) {
    final box = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return globalPosition;
    return box.globalToLocal(globalPosition);
  }

  void _beginPinch() {
    final pts = _pointers.values.take(2).toList();
    if (pts.length < 2) return;
    _pinchStartFocal = (pts[0] + pts[1]) * 0.5;
    _pinchStartDistance = math.max(12.0, (pts[0] - pts[1]).distance);
    _pinchStartMatrix = widget.transformationController.value.clone();
  }

  void _updatePinch() {
    final pts = _pointers.values.take(2).toList();
    if (pts.length < 2) return;
    final curFocal = (pts[0] + pts[1]) * 0.5;
    final curDist = math.max(12.0, (pts[0] - pts[1]).distance);
    final rawScale = curDist / _pinchStartDistance;

    final startScale = _pinchStartMatrix.getMaxScaleOnAxis();
    final targetScale = (startScale * rawScale).clamp(0.85, 20.0);
    final appliedScale = targetScale / math.max(0.01, startScale);

    final next = Matrix4.identity()
      ..translateByDouble(curFocal.dx, curFocal.dy, 0, 1)
      ..scaleByDouble(appliedScale, appliedScale, 1, 1)
      ..translateByDouble(-_pinchStartFocal.dx, -_pinchStartFocal.dy, 0, 1)
      ..multiply(_pinchStartMatrix);

    widget.transformationController.value = next;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final surroundColor =
        widget.deskColors?.background ?? const Color(0xFFFAF7F2);

    return Container(
      key: _viewportKey,
      width: double.infinity,
      height: double.infinity,
      color: surroundColor,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          _pointers[event.pointer] = _globalToViewport(event.position);
          _pointerStartPositions[event.pointer] = event.position;
          _gestureStartTime ??= DateTime.now();
          if (_pointers.length > _gestureMaxFingers) {
            _gestureMaxFingers = _pointers.length;
          }

          if (_pointers.length >= 2) {
            // 2+ fingers: cancel any stray 1-finger stroke / hold timer and switch to pinch/pan or multi-finger tap.
            _holdTimer?.cancel();
            if (_instantEyedropperActive) {
              _instantEyedropperActive = false;
              ctrl.cancelActiveStroke();
            }
            _strokePointerId = null;
            _suppressPaintUntilAllUp = true;
            ctrl.cancelActiveStroke();
            if (_pointers.length == 2) {
              _beginPinch();
            }
            return;
          }

          if (_suppressPaintUntilAllUp) return;

          _strokePointerId = event.pointer;
          _downGlobalPos = event.position;
          _maxPointerMove = 0;
          _gestureExceededTapSlop = false;

          final pt = _globalToLogicalCanvas(event.position);
          if (pt != null) {
            if (ctrl.selectedSticker != null) {
              final hit = ctrl.hitTestSticker(pt);
              if (hit != null) {
                if (hit.id != ctrl.selectedStickerId) {
                  ctrl.selectSticker(hit.id);
                }
                _isDraggingSticker = true;
                _strokePointerId = event.pointer;
                _stickerDragOffset = hit.position - pt;
                return;
              } else {
                ctrl.selectSticker(null);
              }
            }
            ctrl.handlePointerDown(pt);
            final stickerUnderHold = ctrl.hitTestSticker(pt);
            if (stickerUnderHold != null ||
                (ctrl.gestureShortcuts &&
                    ctrl.selectedTool != BrushTool.eyedropper)) {
              _holdTimer?.cancel();
              _holdTimer = Timer(const Duration(milliseconds: 420), () {
                if (!mounted ||
                    _pointers.length != 1 ||
                    _gestureExceededTapSlop ||
                    _suppressPaintUntilAllUp) {
                  return;
                }
                if (stickerUnderHold != null) {
                  ctrl.cancelActiveStroke();
                  ctrl.selectSticker(stickerUnderHold.id);
                  ctrl.triggerHaptic();
                  _isDraggingSticker = true;
                  _stickerDragOffset = stickerUnderHold.position - pt;
                  _showGestureToast('Sticker Selected');
                  return;
                }
                _instantEyedropperActive = true;
                _strokePointerId = null;
                ctrl.startInstantEyedropperAt(pt);
              });
            }
          }
        },
        onPointerMove: (event) {
          if (_pointers.containsKey(event.pointer)) {
            _pointers[event.pointer] = _globalToViewport(event.position);
          }

          final startPos = _pointerStartPositions[event.pointer];
          if (startPos != null &&
              (event.position - startPos).distance > 12.0) {
            _gestureExceededTapSlop = true;
            _holdTimer?.cancel();
          }

          if (_pointers.length >= 2) {
            _updatePinch();
            return;
          }

          if (_instantEyedropperActive) {
            final pt = _globalToLogicalCanvas(event.position);
            if (pt != null) {
              ctrl.updateInstantEyedropper(pt);
            }
            return;
          }

          if (_isDraggingSticker && _strokePointerId == event.pointer) {
            final pt = _globalToLogicalCanvas(event.position);
            if (pt != null) {
              ctrl.updateSelectedSticker(position: pt + _stickerDragOffset);
            }
            return;
          }

          if (_suppressPaintUntilAllUp || _strokePointerId != event.pointer) {
            return;
          }

          if (_downGlobalPos != null) {
            final d = (event.position - _downGlobalPos!).distance;
            if (d > _maxPointerMove) _maxPointerMove = d;
          }

          final pt = _globalToLogicalCanvas(event.position);
          if (pt != null) {
            ctrl.handlePointerMove(pt);
          }
        },
        onPointerUp: (event) {
          _holdTimer?.cancel();
          _pointers.remove(event.pointer);
          _pointerStartPositions.remove(event.pointer);

          if (_isDraggingSticker && _strokePointerId == event.pointer) {
            _isDraggingSticker = false;
            _strokePointerId = null;
          } else if (_instantEyedropperActive) {
            _instantEyedropperActive = false;
            ctrl.finishInstantEyedropper();
            _showGestureToast('Color Picked');
          } else if (!_suppressPaintUntilAllUp &&
              _strokePointerId == event.pointer) {
            _strokePointerId = null;
            if (ctrl.selectedTool == BrushTool.fillBucket) {
              if (_maxPointerMove < 14.0) {
                final pt = _globalToLogicalCanvas(event.position);
                if (pt != null) {
                  ctrl.triggerFillAt(pt);
                }
              }
            } else {
              ctrl.handlePointerUp();
            }
          }

          if (_pointers.isEmpty) {
            if (_gestureMaxFingers >= 2 &&
                !_gestureExceededTapSlop &&
                ctrl.gestureShortcuts &&
                _gestureStartTime != null &&
                DateTime.now().difference(_gestureStartTime!).inMilliseconds <
                    360) {
              if (_gestureMaxFingers == 2 && ctrl.canUndo) {
                ctrl.undo();
                _showGestureToast('Undo');
              } else if (_gestureMaxFingers >= 3 && ctrl.canRedo) {
                ctrl.redo();
                _showGestureToast('Redo');
              }
            }
            _strokePointerId = null;
            _suppressPaintUntilAllUp = false;
            _instantEyedropperActive = false;
            _downGlobalPos = null;
            _gestureStartTime = null;
            _gestureMaxFingers = 0;
            _gestureExceededTapSlop = false;
            _pointerStartPositions.clear();
          }
        },
        onPointerCancel: (event) {
          _holdTimer?.cancel();
          _pointers.remove(event.pointer);
          _pointerStartPositions.remove(event.pointer);
          if (_strokePointerId == event.pointer || _instantEyedropperActive) {
            _strokePointerId = null;
            _instantEyedropperActive = false;
            ctrl.cancelActiveStroke();
          }
          if (_pointers.isEmpty) {
            _suppressPaintUntilAllUp = false;
            _downGlobalPos = null;
            _gestureStartTime = null;
            _gestureMaxFingers = 0;
            _gestureExceededTapSlop = false;
            _pointerStartPositions.clear();
          }
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final vw = constraints.maxWidth;
                    final vh = constraints.maxHeight;
                    if (_lockedPaperSize == null ||
                        _lockedLogicalSize != ctrl.canvasLogicalSize ||
                        (_lockedViewportWidth - vw).abs() > 2.0 ||
                        (_lockedViewportHeight - vh).abs() > 2.0) {
                      _lockedViewportWidth = vw;
                      _lockedViewportHeight = vh;
                      _lockedLogicalSize = ctrl.canvasLogicalSize;
                      final fit = applyBoxFit(
                        BoxFit.contain,
                        ctrl.canvasLogicalSize,
                        Size(
                          math.max(120.0, vw - 20.0),
                          math.max(120.0, vh - 20.0),
                        ),
                      );
                      _lockedPaperSize = fit.destination;
                      _lockedPaperOffset = Offset(
                        (vw - _lockedPaperSize!.width) * 0.5,
                        math.max(
                          10.0,
                          (vh - _lockedPaperSize!.height) * 0.5,
                        ),
                      );
                    }
                    final paperSize = _lockedPaperSize!;
                    final paperOffset = _lockedPaperOffset!;

                    return ValueListenableBuilder<Matrix4>(
                      valueListenable: widget.transformationController,
                      child: SizedBox(
                        width: vw,
                        height: vh,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: paperOffset.dx,
                              top: paperOffset.dy,
                              width: paperSize.width,
                              height: paperSize.height,
                              child: RepaintBoundary(
                              child: Container(
                                key: _paperKey,
                                decoration: BoxDecoration(
                                  color: ctrl.currentPage.isSticker
                                      ? Colors.transparent
                                      : ctrl.paperColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: ctrl.currentPage.isSticker
                                      ? null
                                      : Border.all(
                                          color: Colors.black
                                              .withValues(alpha: 0.08),
                                          width: 1,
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
                                  key: const ValueKey('canvas_paper_surface'),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      // Layer 1: Sticker transparency mat + vinyl cutout, OR full paper tone & grain
                                      if (ctrl.currentPage.isSticker) ...[
                                        const CustomPaint(
                                          painter:
                                              TransparencyCheckerboardPainter(),
                                        ),
                                        CustomPaint(
                                          painter: StickerVinylBasePainter(
                                            stickerBaseImage:
                                                ctrl.currentArt?.stickerBaseImage,
                                            paperColor: ctrl.paperColor,
                                            paperTexture: ctrl.paperTexture,
                                          ),
                                        ),
                                      ] else ...[
                                        ColoredBox(color: ctrl.paperColor),
                                        if (ctrl.paperTexture !=
                                            PaperTextureKind.smooth)
                                          IgnorePointer(
                                            child: RepaintBoundary(
                                              child: CustomPaint(
                                                painter: PaperTexturePainter(
                                                  kind: ctrl.paperTexture,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],

                                      // Layer 2: Committed coloring + live active stroke
                                      CustomPaint(
                                        painter: _ColoringLayerPainter(
                                          logicalSize: ctrl.canvasLogicalSize,
                                          committedImage: ctrl.currentLayerImage,
                                          stickerBaseImage:
                                              ctrl.currentArt?.stickerBaseImage,
                                          activeStroke: ctrl.activeStroke,
                                          textures: ctrl.textures,
                                          pointCount:
                                              ctrl.activeStroke?.points.length ??
                                                  0,
                                          hasClipMask:
                                              ctrl.activeStroke?.clipMask != null,
                                        ),
                                      ),

                                      // 1-Tap Finishing Overlay (glow, grain, sparkle, vignette)
                                      if (ctrl.finishingEffect !=
                                          FinishingEffectKind.none)
                                        IgnorePointer(
                                          child: CustomPaint(
                                            painter: FinishingEffectPainter(
                                              effect: ctrl.finishingEffect,
                                              intensity: ctrl.effectIntensity,
                                            ),
                                          ),
                                        ),

                                      // Layer 3: Crisp black outlines always on top
                                      IgnorePointer(
                                        child: RepaintBoundary(
                                          child: CustomPaint(
                                            painter: _OutlineLayerPainter(
                                              outlineOverlay:
                                                  ctrl.currentArt?.outlineOverlay,
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Placed stickers layer (strictly clipped by outer ClipRRect!)
                                      if (ctrl.currentStickers.isNotEmpty)
                                        IgnorePointer(
                                          child: CustomPaint(
                                            painter: _PlacedStickersPainter(
                                              stickers: ctrl.currentStickers,
                                              selectedStickerId:
                                                  ctrl.selectedStickerId,
                                              logicalSize: ctrl.canvasLogicalSize,
                                              paperColor: ctrl.paperColor,
                                              accentColor:
                                                  widget.deskColors?.accent ??
                                                      const Color(0xFF3B82F6),
                                            ),
                                          ),
                                        ),

                                      // Subtle Symmetry axis guide lines
                                      if (ctrl.symmetryMode != SymmetryMode.off)
                                        IgnorePointer(
                                          child: CustomPaint(
                                            painter: _SymmetryGuidePainter(
                                              mode: ctrl.symmetryMode,
                                              color: widget.deskColors?.accent ??
                                                  const Color(0xFF3B82F6),
                                            ),
                                          ),
                                        ),

                                      // Eyedropper loupe preview
                                      if (ctrl.eyedropperPoint != null &&
                                          ctrl.eyedropperColor != null)
                                        _EyedropperLoupe(
                                          logicalPoint: ctrl.eyedropperPoint!,
                                          logicalSize: ctrl.canvasLogicalSize,
                                          color: ctrl.eyedropperColor!,
                                        ),

                                      if (ctrl.isLoadingPage)
                                        Container(
                                          color: (widget.deskColors?.surface ??
                                                  Colors.white)
                                              .withValues(alpha: 0.82),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: widget.deskColors?.accent,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            ),
                          ],
                        ),
                      ),
                      builder: (_, matrix, cachedCanvas) => Transform(
                        transform: matrix,
                        alignment: Alignment.topLeft,
                        child: cachedCanvas,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Subtle zoom level & reset chip when zoomed/panned (isolated listenable rebuild)
            ValueListenableBuilder<Matrix4>(
              valueListenable: widget.transformationController,
              builder: (_, matrix, _) {
                final currentScale = matrix.getMaxScaleOnAxis();
                final isZoomed =
                    (currentScale - 1.0).abs() > 0.04 || !matrix.isIdentity();
                if (!isZoomed) return const SizedBox.shrink();
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 8,
                  child: Center(
                    child: Material(
                      color: (widget.deskColors?.surface ?? Colors.white)
                          .withValues(alpha: 0.94),
                      elevation: 2,
                      shadowColor:
                          widget.deskColors?.shadow ?? Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: widget.deskColors?.border ??
                              const Color(0xFFE2E8F0),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          widget.transformationController.value =
                              Matrix4.identity();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(currentScale * 100).round()}%',
                                style: TextStyle(
                                  color: widget.deskColors?.textPrimary ??
                                      const Color(0xFF0F172A),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Reset',
                                style: TextStyle(
                                  color: widget.deskColors?.accent ??
                                      const Color(0xFF2563EB),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Brief non-blocking gesture pill toast (Undo / Redo / Color Picked)
            if (_gestureToast != null)
              Positioned(
                top: 10,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF18181B).withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        _gestureToast!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ColoringLayerPainter extends CustomPainter {
  const _ColoringLayerPainter({
    required this.logicalSize,
    required this.committedImage,
    required this.stickerBaseImage,
    required this.activeStroke,
    required this.textures,
    required this.pointCount,
    required this.hasClipMask,
  });

  final Size logicalSize;
  final ui.Image? committedImage;
  final ui.Image? stickerBaseImage;
  final StrokeData? activeStroke;
  final TextureCache textures;
  final int pointCount;
  final bool hasClipMask;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / logicalSize.width,
      size.height / logicalSize.height,
    );

    final fullRect = Rect.fromLTWH(
      0,
      0,
      logicalSize.width,
      logicalSize.height,
    );
    if (stickerBaseImage != null) {
      canvas.saveLayer(fullRect, Paint());
    }
    final stroke = activeStroke;
    final mask = stroke?.clipMask;
    final isErasing = stroke?.tool == BrushTool.eraser;
    final branches = stroke == null
        ? const <List<Offset>>[]
        : SymmetryGeometry.expandPoints(
            stroke.points,
            logicalSize,
            stroke.symmetryMode,
          );

    if (isErasing && mask != null) {
      if (committedImage != null) {
        canvas.saveLayer(fullRect, Paint());
        canvas.drawImage(committedImage!, Offset.zero, Paint());
        for (int i = 0; i < branches.length; i++) {
          final branchMask = i < stroke!.symmetryClipMasks.length
              ? stroke.symmetryClipMasks[i]
              : mask;
          if (branchMask != null) {
            canvas.drawImage(
              branchMask.maskImage,
              Offset.zero,
              Paint()..blendMode = BlendMode.dstOut,
            );
          }
        }
        canvas.restore();

        for (int i = 0; i < branches.length; i++) {
          final branchMask = i < stroke!.symmetryClipMasks.length
              ? stroke.symmetryClipMasks[i]
              : mask;
          if (branchMask == null) continue;
          final branchStroke =
              stroke.copyWithPoints(branches[i], overrideMask: branchMask);
          canvas.saveLayer(branchMask.bounds, Paint());
          canvas.drawImage(committedImage!, Offset.zero, Paint());
          canvas.drawImage(
            branchMask.maskImage,
            Offset.zero,
            Paint()..blendMode = BlendMode.dstIn,
          );
          BrushRenderer.paintStroke(canvas, branchStroke, textures);
          canvas.restore();
        }
      }
    } else if (isErasing) {
      canvas.saveLayer(fullRect, Paint());
      if (committedImage != null) {
        canvas.drawImage(committedImage!, Offset.zero, Paint());
      }
      for (int i = 0; i < branches.length; i++) {
        BrushRenderer.paintStroke(
          canvas,
          stroke!.copyWithPoints(branches[i]),
          textures,
        );
      }
      canvas.restore();
    } else {
      if (committedImage != null) {
        canvas.drawImage(committedImage!, Offset.zero, Paint());
      }
      if (stroke != null) {
        for (int i = 0; i < branches.length; i++) {
          final branchMask = i < stroke.symmetryClipMasks.length
              ? stroke.symmetryClipMasks[i]
              : mask;
          final branchStroke =
              stroke.copyWithPoints(branches[i], overrideMask: branchMask);
          if (branchMask != null) {
            canvas.saveLayer(branchMask.bounds, Paint());
            BrushRenderer.paintStroke(canvas, branchStroke, textures);
            canvas.drawImage(
              branchMask.maskImage,
              Offset.zero,
              Paint()..blendMode = BlendMode.dstIn,
            );
            canvas.restore();
          } else {
            BrushRenderer.paintStroke(canvas, branchStroke, textures);
          }
        }
      }
    }

    if (stickerBaseImage != null) {
      canvas.drawImage(
        stickerBaseImage!,
        Offset.zero,
        Paint()..blendMode = BlendMode.dstIn,
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ColoringLayerPainter oldDelegate) =>
      oldDelegate.logicalSize != logicalSize ||
      oldDelegate.committedImage != committedImage ||
      oldDelegate.stickerBaseImage != stickerBaseImage ||
      oldDelegate.activeStroke != activeStroke ||
      oldDelegate.pointCount != pointCount ||
      oldDelegate.hasClipMask != hasClipMask;
}

class _PlacedStickersPainter extends CustomPainter {
  const _PlacedStickersPainter({
    required this.stickers,
    required this.selectedStickerId,
    required this.logicalSize,
    required this.paperColor,
    required this.accentColor,
  });

  final List<PlacedSticker> stickers;
  final String? selectedStickerId;
  final Size logicalSize;
  final Color paperColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / logicalSize.width,
      size.height / logicalSize.height,
    );

    final lightPaper = paperColor.computeLuminance() > 0.5;
    for (final s in stickers) {
      final img = s.image as ui.Image?;
      if (img == null) continue;
      canvas.save();
      canvas.translate(s.position.dx, s.position.dy);
      canvas.rotate(s.angleDeg * math.pi / 180.0);
      final dims = s.logicalDimensions;
      final dst = Rect.fromCenter(
        center: Offset.zero,
        width: dims.width,
        height: dims.height,
      );
      final paint = Paint()..filterQuality = FilterQuality.medium;
      if (s.isCardAsset && lightPaper) {
        paint.blendMode = BlendMode.multiply;
      }
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        dst,
        paint,
      );
      if (s.id == selectedStickerId) {
        canvas.drawRect(
          dst,
          Paint()
            ..color = accentColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.0,
        );
        final corner = Offset(dst.right, dst.bottom);
        canvas.drawCircle(corner, 12.0, Paint()..color = accentColor);
        canvas.drawCircle(corner, 6.0, Paint()..color = Colors.white);
      }
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlacedStickersPainter oldDelegate) =>
      oldDelegate.stickers != stickers ||
      oldDelegate.selectedStickerId != selectedStickerId ||
      oldDelegate.logicalSize != logicalSize ||
      oldDelegate.paperColor != paperColor ||
      oldDelegate.accentColor != accentColor;
}

class _OutlineLayerPainter extends CustomPainter {
  const _OutlineLayerPainter({required this.outlineOverlay});

  final ui.Image? outlineOverlay;

  @override
  void paint(Canvas canvas, Size size) {
    final img = outlineOverlay;
    if (img == null) return;
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(covariant _OutlineLayerPainter oldDelegate) =>
      oldDelegate.outlineOverlay != outlineOverlay;
}

class _SymmetryGuidePainter extends CustomPainter {
  const _SymmetryGuidePainter({required this.mode, required this.color});

  final SymmetryMode mode;
  final Color color;

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total <= 1) return;
    const dash = 8.0;
    const gap = 6.0;
    final dir = (b - a) / total;
    double d = 0;
    while (d < total) {
      final p1 = a + dir * d;
      final p2 = a + dir * math.min(d + dash, total);
      canvas.drawLine(p1, p2, paint);
      d += dash + gap;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (mode == SymmetryMode.off) return;
    final p = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final cx = size.width * 0.5;
    final cy = size.height * 0.5;

    if (mode == SymmetryMode.mirrorH ||
        mode == SymmetryMode.quadrant ||
        mode == SymmetryMode.mandala8) {
      _drawDashedLine(canvas, Offset(cx, 0), Offset(cx, size.height), p);
    }
    if (mode == SymmetryMode.mirrorV ||
        mode == SymmetryMode.quadrant ||
        mode == SymmetryMode.mandala8) {
      _drawDashedLine(canvas, Offset(0, cy), Offset(size.width, cy), p);
    }
    if (mode == SymmetryMode.mandala8) {
      final span = math.min(cx, cy);
      _drawDashedLine(
        canvas,
        Offset(cx - span, cy - span),
        Offset(cx + span, cy + span),
        p,
      );
      _drawDashedLine(
        canvas,
        Offset(cx + span, cy - span),
        Offset(cx - span, cy + span),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SymmetryGuidePainter oldDelegate) =>
      oldDelegate.mode != mode || oldDelegate.color != color;
}

class _EyedropperLoupe extends StatelessWidget {
  const _EyedropperLoupe({
    required this.logicalPoint,
    required this.logicalSize,
    required this.color,
  });

  final Offset logicalPoint;
  final Size logicalSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final x =
            (logicalPoint.dx / logicalSize.width) * constraints.maxWidth;
        final y = (logicalPoint.dy / logicalSize.height) *
            constraints.maxHeight;
        final top = (y - 78).clamp(8.0, constraints.maxHeight - 64);
        final left = (x - 28).clamp(8.0, constraints.maxWidth - 64);

        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
