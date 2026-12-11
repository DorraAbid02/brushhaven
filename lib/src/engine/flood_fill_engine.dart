import 'dart:collection';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class PreparedPageArt {
  PreparedPageArt({
    required this.width,
    required this.height,
    required this.outlineOverlay,
    required this.wallMask,
    required this.regionIds,
  });

  final int width;
  final int height;
  final ui.Image outlineOverlay;
  final Uint8List wallMask;
  final Int32List regionIds;

  final Map<int, FloodFillResult> _cachedRegionMasks = {};

  FloodFillResult? getCachedMask(int regionId) => _cachedRegionMasks[regionId];

  void cacheMask(int regionId, FloodFillResult result) {
    if (_cachedRegionMasks.length >= 24) {
      final firstKey = _cachedRegionMasks.keys.first;
      _cachedRegionMasks.remove(firstKey)?.dispose();
    }
    _cachedRegionMasks[regionId] = result;
  }

  void dispose() {
    outlineOverlay.dispose();
    for (final res in _cachedRegionMasks.values) {
      res.dispose();
    }
    _cachedRegionMasks.clear();
  }
}

class FloodFillResult {
  FloodFillResult({
    required this.regionId,
    required this.maskImage,
    required this.bounds,
  });

  final int regionId;
  final ui.Image maskImage;
  final Rect bounds;

  void dispose() => maskImage.dispose();
}

/// Converts vector line-art into a transparent top outline overlay + connected region map,
/// and provides synchronous cached region masks for Tap-to-Fill and Stay-Inside-Lines clipping.
class FloodFillEngine {
  FloodFillEngine._();

  static Future<PreparedPageArt> preparePageArt({
    required int width,
    required int height,
    void Function(Canvas canvas, Size size)? drawLineArt,
    String? assetPath,
  }) async {
    final ui.Image rawImage;
    if (assetPath != null) {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: width,
        targetHeight: height,
      );
      final frame = await codec.getNextFrame();
      rawImage = frame.image;
      codec.dispose();
    } else if (drawLineArt != null) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      drawLineArt(canvas, Size(width.toDouble(), height.toDouble()));
      final picture = recorder.endRecording();
      rawImage = await picture.toImage(width, height);
      picture.dispose();
    } else {
      throw ArgumentError('Either assetPath or drawLineArt must be provided.');
    }

    final byteData = await rawImage.toByteData(format: ui.ImageByteFormat.rawRgba);
    rawImage.dispose();
    if (byteData == null) {
      throw StateError('Failed to extract page line-art bytes.');
    }

    final rgba = byteData.buffer.asUint8List();
    final pixelCount = width * height;
    final wallMask = Uint8List(pixelCount);
    final inkRgba = Uint8List(rgba.length);

    for (int i = 0; i < pixelCount; i++) {
      final offset = i * 4;
      final r = rgba[offset];
      final g = rgba[offset + 1];
      final b = rgba[offset + 2];
      final lum = (r + g + b) ~/ 3;
      // Treat warm/off-white paper backgrounds (lum >= 225) as fully transparent
      // while preserving crisp dark line-art ink and smooth anti-aliased edges.
      final inkAlpha = lum >= 225
          ? 0
          : ((225 - lum) * 255 ~/ 175).clamp(0, 255);

      inkRgba[offset] = 18;
      inkRgba[offset + 1] = 18;
      inkRgba[offset + 2] = 22;
      inkRgba[offset + 3] = inkAlpha;

      wallMask[i] = lum <= 145 ? 1 : 0;
    }

    final regionIds = _computeConnectedRegions(wallMask, width, height);

    final buffer = await ui.ImmutableBuffer.fromUint8List(inkRgba);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    final outlineOverlay = frame.image;
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();

    return PreparedPageArt(
      width: width,
      height: height,
      outlineOverlay: outlineOverlay,
      wallMask: wallMask,
      regionIds: regionIds,
    );
  }

  static Int32List _computeConnectedRegions(Uint8List wall, int w, int h) {
    final total = w * h;
    final regionIds = Int32List(total);
    final queue = Int32List(total);
    int nextId = 1;

    for (int start = 0; start < total; start++) {
      if (wall[start] == 1 || regionIds[start] != 0) continue;

      final id = nextId++;
      int head = 0;
      int tail = 0;
      queue[tail++] = start;
      regionIds[start] = id;

      while (head < tail) {
        final idx = queue[head++];
        final y = idx ~/ w;
        final x = idx - y * w;

        if (x > 0) {
          final left = idx - 1;
          if (wall[left] == 0 && regionIds[left] == 0) {
            regionIds[left] = id;
            queue[tail++] = left;
          }
        }
        if (x < w - 1) {
          final right = idx + 1;
          if (wall[right] == 0 && regionIds[right] == 0) {
            regionIds[right] = id;
            queue[tail++] = right;
          }
        }
        if (y > 0) {
          final up = idx - w;
          if (wall[up] == 0 && regionIds[up] == 0) {
            regionIds[up] = id;
            queue[tail++] = up;
          }
        }
        if (y < h - 1) {
          final down = idx + w;
          if (wall[down] == 0 && regionIds[down] == 0) {
            regionIds[down] = id;
            queue[tail++] = down;
          }
        }
      }
    }

    return regionIds;
  }

  /// Synchronously returns a cached or freshly rasterized 1px-dilated region mask.
  /// Synchronous execution prevents live-stroke flicker and async pointer race bugs.
  static FloodFillResult? computeRegionMaskSync({
    required PreparedPageArt art,
    required Offset tapPoint,
  }) {
    final w = art.width;
    final h = art.height;
    final regionIds = art.regionIds;

    int startX = tapPoint.dx.round().clamp(0, w - 1);
    int startY = tapPoint.dy.round().clamp(0, h - 1);
    int regionId = regionIds[startY * w + startX];

    if (regionId == 0) {
      final snapped = _findNearestOpenPixel(
        art.wallMask,
        w,
        h,
        startX,
        startY,
        maxRadius: 6,
      );
      if (snapped == null) return null;
      startX = snapped.$1;
      startY = snapped.$2;
      regionId = regionIds[startY * w + startX];
      if (regionId == 0) return null;
    }

    final cached = art.getCachedMask(regionId);
    if (cached != null) return cached;

    final filled = Uint8List(w * h);
    final queue = ListQueue<int>(4096);
    queue.add(startY * w + startX);

    final spans = <(int y, int x1, int x2)>[];
    int minX = startX;
    int maxX = startX;
    int minY = startY;
    int maxY = startY;

    while (queue.isNotEmpty) {
      final idx = queue.removeFirst();
      if (filled[idx] == 1 || regionIds[idx] != regionId) continue;

      final y = idx ~/ w;
      int x = idx - y * w;

      while (x > 0 &&
          regionIds[y * w + (x - 1)] == regionId &&
          filled[y * w + (x - 1)] == 0) {
        x--;
      }

      final xStart = x;
      bool spanAbove = false;
      bool spanBelow = false;
      final rowOffset = y * w;

      while (x < w &&
          regionIds[rowOffset + x] == regionId &&
          filled[rowOffset + x] == 0) {
        filled[rowOffset + x] = 1;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;

        if (y > 0) {
          final upIdx = (y - 1) * w + x;
          final openUp = regionIds[upIdx] == regionId && filled[upIdx] == 0;
          if (!spanAbove && openUp) {
            queue.add(upIdx);
            spanAbove = true;
          } else if (spanAbove && !openUp) {
            spanAbove = false;
          }
        }

        if (y < h - 1) {
          final downIdx = (y + 1) * w + x;
          final openDown = regionIds[downIdx] == regionId && filled[downIdx] == 0;
          if (!spanBelow && openDown) {
            queue.add(downIdx);
            spanBelow = true;
          } else if (spanBelow && !openDown) {
            spanBelow = false;
          }
        }
        x++;
      }

      spans.add((y, xStart, x - 1));
    }

    final padMinX = (minX - 1).clamp(0, w - 1);
    final padMaxX = (maxX + 1).clamp(0, w - 1);
    final padMinY = (minY - 1).clamp(0, h - 1);
    final padMaxY = (maxY + 1).clamp(0, h - 1);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
    final whitePaint = Paint()
      ..color = Colors.white
      ..isAntiAlias = false;

    for (final (y, x1, x2) in spans) {
      final left = (x1 - 1).clamp(0, w - 1).toDouble();
      final right = (x2 + 2).clamp(0, w).toDouble();
      final top = (y - 1).clamp(0, h - 1).toDouble();
      final bottom = (y + 2).clamp(0, h).toDouble();
      canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), whitePaint);
    }

    final picture = recorder.endRecording();
    final maskImage = picture.toImageSync(w, h);
    picture.dispose();

    final result = FloodFillResult(
      regionId: regionId,
      maskImage: maskImage,
      bounds: Rect.fromLTRB(
        padMinX.toDouble(),
        padMinY.toDouble(),
        (padMaxX + 1).toDouble(),
        (padMaxY + 1).toDouble(),
      ),
    );
    art.cacheMask(regionId, result);
    return result;
  }

  static (int, int)? _findNearestOpenPixel(
    Uint8List wall,
    int w,
    int h,
    int cx,
    int cy, {
    required int maxRadius,
  }) {
    for (int r = 1; r <= maxRadius; r++) {
      for (int dy = -r; dy <= r; dy++) {
        final y = cy + dy;
        if (y < 0 || y >= h) continue;
        for (int dx = -r; dx <= r; dx++) {
          final x = cx + dx;
          if (x < 0 || x >= w) continue;
          if (wall[y * w + x] == 0) return (x, y);
        }
      }
    }
    return null;
  }
}
