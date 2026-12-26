import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a phone's front camera is in its screen. No interface of the kernel's
/// says it, so the system's builder does, in a file; docs/hardware/FRONT_CAMERA.md.
@immutable
final class FrontCamera {
  const FrontCamera({
    required this.center,
    this.underDisplay = false,
    this.radius,
  });

  /// The middle of the camera as fractions of the screen's width and height,
  /// with the phone upright.
  final Offset center;

  /// Whether it is behind the pixels, where nothing of it is seen.
  final bool underDisplay;

  /// Optional cutout radius as a fraction of the panel's upright width.
  final double? radius;

  static const path = '/etc/denial/front-camera.json';

  /// Extra horizontal clearance (in logical pixels) needed on the left or right
  /// edge of the top status bar to keep text and icons clear of a corner
  /// punch-hole camera. Centered, under-display, and landscape layouts need
  /// none.
  ({double left, double right}) cornerCutoutClearance(Size screen) {
    if (underDisplay || screen.height < screen.width) {
      return (left: 0, right: 0);
    }
    final halfHole = radius ?? 0.032;
    const margin = 12.0;
    if (center.dx < 0.35) {
      return (left: (center.dx + halfHole) * screen.width + margin, right: 0);
    }
    if (center.dx > 0.65) {
      return (
        left: 0,
        right: (1.0 - center.dx + halfHole) * screen.width + margin,
      );
    }
    return (left: 0, right: 0);
  }

  /// Logical Y coordinate of a visible top-edge punch-hole camera's center in
  /// portrait, so the status bar text and icons align horizontally with the
  /// cutout (matching Android). Returns null for under-display, landscape, or
  /// non-top-edge cameras.
  double? statusBarCenterY(Size screen) {
    if (underDisplay || screen.height < screen.width || center.dy > 0.12) {
      return null;
    }
    return center.dy * screen.height;
  }

  /// What [text], the file's content, says; null when it says no place on the
  /// panel.
  static FrontCamera? parse(String text) {
    final Object? place;
    try {
      place = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (place
        case {
          'panel_width': final num width,
          'panel_height': final num height,
          'center_x': final num x,
          'center_y': final num y,
        }
        when x > 0 && y > 0 && x < width && y < height) {
      final rawRadius = place['radius'];
      final parsedRadius = rawRadius is num && rawRadius > 0 && rawRadius < width / 2
          ? rawRadius / width
          : null;
      return FrontCamera(
        center: Offset(x / width, y / height),
        underDisplay: place['under_display'] == true,
        radius: parsedRadius,
      );
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is FrontCamera &&
      other.center == center &&
      other.underDisplay == underDisplay &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(center, underDisplay, radius);
}

/// The phone's front camera; null where nothing says that there is one in the
/// screen. It is read once.
final frontCameraProvider = Provider<FrontCamera?>((ref) {
  try {
    return FrontCamera.parse(File(FrontCamera.path).readAsStringSync());
  } on FileSystemException {
    return null;
  }
});
