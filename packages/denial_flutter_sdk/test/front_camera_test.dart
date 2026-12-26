import 'dart:ui';

import 'package:denial_flutter_sdk/environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a camera is a place on the panel', () {
    expect(
      FrontCamera.parse(
        '{"panel_width": 1264, "panel_height": 2780, '
        '"center_x": 632, "center_y": 79}',
      ),
      const FrontCamera(center: Offset(0.5, 79 / 2780)),
    );
    expect(
      FrontCamera.parse(
        '{"panel_width": 1000, "panel_height": 2000, "center_x": 500, '
        '"center_y": 80.5, "under_display": true, "later": 1}',
      ),
      const FrontCamera(center: Offset(0.5, 0.04025), underDisplay: true),
    );
  });

  test('corner punch-hole cameras reserve status bar clearance', () {
    final ferrari = FrontCamera.parse(
      '{"panel_width": 1440, "panel_height": 3216, '
      '"center_x": 154, "center_y": 83, "radius": 43}',
    )!;
    expect(ferrari.radius, closeTo(43 / 1440, 1e-9));
    final portrait = ferrari.cornerCutoutClearance(const Size(480, 1072));
    expect(portrait.left, closeTo(197 / 1440 * 480 + 12.0, 1e-6));
    expect(portrait.right, 0);
    expect(
      ferrari.cornerCutoutClearance(const Size(1072, 480)),
      (left: 0.0, right: 0.0),
    );

    const centered = FrontCamera(center: Offset(0.5, 0.03));
    expect(
      centered.cornerCutoutClearance(const Size(480, 1072)),
      (left: 0.0, right: 0.0),
    );
  });

  test('top-edge punch-hole cameras provide portrait status bar center Y', () {
    final ferrari = FrontCamera.parse(
      '{"panel_width": 1440, "panel_height": 3216, '
      '"center_x": 154, "center_y": 83, "radius": 43}',
    )!;
    expect(
      ferrari.statusBarCenterY(const Size(640, 1429.3333333333333)),
      closeTo(83 / 2.25, 1e-6),
    );
    expect(
      ferrari.statusBarCenterY(const Size(480, 1072)),
      closeTo(83 / 3.0, 1e-6),
    );
    expect(ferrari.statusBarCenterY(const Size(1072, 480)), isNull);

    const underDisplay = FrontCamera(
      center: Offset(0.5, 0.03),
      underDisplay: true,
    );
    expect(underDisplay.statusBarCenterY(const Size(480, 1072)), isNull);

    const lower = FrontCamera(center: Offset(0.5, 0.25));
    expect(lower.statusBarCenterY(const Size(480, 1072)), isNull);
  });

  test('anything else is no camera', () {
    for (final text in [
      '',
      '[]',
      '{}',
      '{"panel_width": 1000, "panel_height": 2000, "center_x": 500}',
      '{"panel_width": 0, "panel_height": 0, "center_x": 0, "center_y": 0}',
      '{"panel_width": 1000, "panel_height": 2000, "center_x": 500, '
          '"center_y": 2000}',
      '{"panel_width": "1000", "panel_height": 2000, "center_x": 500, '
          '"center_y": 80}',
    ]) {
      expect(FrontCamera.parse(text), isNull, reason: text);
    }
  });
}
