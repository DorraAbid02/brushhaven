import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class PreparedPageArt {
  PreparedPageArt({
    required this.width,
    required this.height,
    required this.outlineOverlay,
    required this.wallMask,
    required this.regionIds,
    this.stickerBaseImage,
  });

  final int width;
  final int height;
  final ui.Image outlineOverlay;
  final Uint8List wallMask;
  final Int32List regionIds;
  final ui.Image? stickerBaseImage;

  bool get isSticker => stickerBaseImage != null;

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
    stickerBaseImage?.dispose();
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

/// Converts vector or raster line-art into a transparent top outline overlay +
/// connected region map, and provides synchronous cached region masks for
/// Tap-to-Fill and Stay-Inside-Lines clipping.
class FloodFillEngine {
  FloodFillEngine._();

  /// Instant synchronous blank-canvas preparation with zero outline lines,
  /// zero offscreen byte extraction, and no UI-blocking region BFS.
  static PreparedPageArt prepareBlankArtSync({
    required int width,
    required int height,
  }) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder, const Rect.fromLTWH(0, 0, 1, 1));
    final picture = recorder.endRecording();
    final emptyOverlay = picture.toImageSync(1, 1);
    picture.dispose();

    final pixelCount = width * height;
    return PreparedPageArt(
      width: width,
      height: height,
      outlineOverlay: emptyOverlay,
      wallMask: Uint8List(pixelCount),
      regionIds: Int32List(pixelCount)..fillRange(0, pixelCount, 1),
    );
  }

  static Future<PreparedPageArt> preparePageArt({
    required int width,
    required int height,
    void Function(Canvas canvas, Size size)? drawLineArt,
    String? assetPath,
    bool isSticker = false,
  }) async {
    final ui.Image rawImage;
    if (assetPath != null) {
      final data = await rootBundle.load(assetPath);
      if (isSticker) {
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        final decoded = frame.image;
        codec.dispose();

        final srcW = decoded.width.toDouble();
        final srcH = decoded.height.toDouble();
        final maxSide = math.min(width, height) - 48.0;
        final fitted = applyBoxFit(
          BoxFit.contain,
          Size(srcW, srcH),
          Size(maxSide, maxSide),
        );
        final dstRect = Rect.fromCenter(
          center: Offset(width / 2, height / 2),
          width: fitted.destination.width,
          height: fitted.destination.height,
        );

        final recorder = ui.PictureRecorder();
        final canvas = Canvas(
          recorder,
          Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        );
        canvas.drawImageRect(
          decoded,
          Rect.fromLTWH(0, 0, srcW, srcH),
          dstRect,
          Paint()..filterQuality = FilterQuality.high,
        );
        final picture = recorder.endRecording();
        rawImage = await picture.toImage(width, height);
        picture.dispose();
        decoded.dispose();
      } else {
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(),
          targetWidth: width,
          targetHeight: height,
        );
        final frame = await codec.getNextFrame();
        rawImage = frame.image;
        codec.dispose();
      }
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
    final req = _PrepareArtRequest(
      rgba: rgba,
      width: width,
      height: height,
      isSticker: isSticker,
    );
    final buffers = kIsWeb
        ? _buildPreparedMaskBuffers(req)
        : await compute(_buildPreparedMaskBuffers, req);

    final outlineOverlay = await _decodeRgbaImage(buffers.inkRgba, width, height);
    final stickerBaseImage = buffers.stickerRgba == null
        ? null
        : await _decodeRgbaImage(buffers.stickerRgba!, width, height);

    return PreparedPageArt(
      width: width,
      height: height,
      outlineOverlay: outlineOverlay,
      wallMask: buffers.wallMask,
      regionIds: buffers.regionIds,
      stickerBaseImage: stickerBaseImage,
    );
  }

  static Future<ui.Image> _decodeRgbaImage(
    Uint8List rgba,
    int width,
    int height,
  ) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    final image = frame.image;
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
    return image;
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

  static _PrepareArtBuffers _buildPreparedMaskBuffers(_PrepareArtRequest req) {
    final rgba = req.rgba;
    final width = req.width;
    final height = req.height;
    final isSticker = req.isSticker;
    final pixelCount = width * height;
    final wallMask = Uint8List(pixelCount);
    final inkRgba = Uint8List(rgba.length);
    final stickerRgba = isSticker ? Uint8List(rgba.length) : null;

    for (int i = 0; i < pixelCount; i++) {
      final offset = i * 4;
      final r = rgba[offset];
      final g = rgba[offset + 1];
      final b = rgba[offset + 2];
      final a = rgba[offset + 3];

      if (isSticker && a < 36) {
        inkRgba[offset] = 18;
        inkRgba[offset + 1] = 18;
        inkRgba[offset + 2] = 22;
        inkRgba[offset + 3] = 0;
        wallMask[i] = 1;
        stickerRgba![offset] = 255;
        stickerRgba[offset + 1] = 255;
        stickerRgba[offset + 2] = 255;
        stickerRgba[offset + 3] = 0;
        continue;
      }

      final lum = (r + g + b) ~/ 3;
      var inkAlpha = lum >= 225
          ? 0
          : ((225 - lum) * 255 ~/ 175).clamp(0, 255);
      if (isSticker && a < 255) {
        inkAlpha = (inkAlpha * a ~/ 255).clamp(0, 255);
      }

      inkRgba[offset] = 18;
      inkRgba[offset + 1] = 18;
      inkRgba[offset + 2] = 22;
      inkRgba[offset + 3] = inkAlpha;

      if (stickerRgba != null) {
        stickerRgba[offset] = 255;
        stickerRgba[offset + 1] = 255;
        stickerRgba[offset + 2] = 255;
        stickerRgba[offset + 3] = a >= 180 ? 255 : a;
      }

      wallMask[i] = lum <= 145 ? 1 : 0;
    }

    final regionIds = _computeConnectedRegions(wallMask, width, height);
    return _PrepareArtBuffers(
      wallMask: wallMask,
      regionIds: regionIds,
      inkRgba: inkRgba,
      stickerRgba: stickerRgba,
    );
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

class _PrepareArtRequest {
  const _PrepareArtRequest({
    required this.rgba,
    required this.width,
    required this.height,
    required this.isSticker,
  });

  final Uint8List rgba;
  final int width;
  final int height;
  final bool isSticker;
}

class _PrepareArtBuffers {
  const _PrepareArtBuffers({
    required this.wallMask,
    required this.regionIds,
    required this.inkRgba,
    required this.stickerRgba,
  });

  final Uint8List wallMask;
  final Int32List regionIds;
  final Uint8List inkRgba;
  final Uint8List? stickerRgba;
}
