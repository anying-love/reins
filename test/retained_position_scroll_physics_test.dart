import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reins/Utils/retained_position_scroll_physics.dart';

/// A snapshot of the list at rest, the way the framework hands it to the
/// physics. The list is reversed, so the newest message sits at the offset
/// zero and the history extends towards [maxScrollExtent].
FixedScrollMetrics _metrics({
  required double pixels,
  required double maxScrollExtent,
  double viewportDimension = 716,
}) {
  return FixedScrollMetrics(
    minScrollExtent: 0,
    maxScrollExtent: maxScrollExtent,
    pixels: pixels,
    viewportDimension: viewportDimension,
    axisDirection: AxisDirection.up,
    devicePixelRatio: 3.0,
  );
}

/// The chain the list runs on: the retained position on top of what Android
/// gives the [CustomScrollView] by default.
RetainedPositionScrollPhysics _physics(WidgetSizeProxy proxy) {
  return RetainedPositionScrollPhysics(widgetSizeProxy: proxy).applyTo(
    const ClampingScrollPhysics().applyTo(const RangeMaintainingScrollPhysics()),
  ) as RetainedPositionScrollPhysics;
}

double _adjust(
  ScrollPhysics physics,
  ScrollMetrics oldPosition,
  ScrollMetrics newPosition, {
  bool isScrolling = false,
  double velocity = 0,
}) {
  return physics.adjustPositionForNewDimensions(
    oldPosition: oldPosition,
    newPosition: newPosition,
    isScrolling: isScrolling,
    velocity: velocity,
  );
}

void main() {
  group('WidgetSizeProxy', () {
    test('hands a reported change out once', () {
      final proxy = WidgetSizeProxy()..reportHeightChange(180);

      expect(proxy.takeHeightChange(), 180);
      expect(proxy.takeHeightChange(), 0);
    });

    test('adds the changes of one frame up', () {
      // The viewport lays its slivers out again after a corrected offset, so
      // one frame can measure the newest message more than once.
      final proxy = WidgetSizeProxy()
        ..reportHeightChange(100)
        ..reportHeightChange(80);

      expect(proxy.takeHeightChange(), 180);
    });
  });

  group('RetainedPositionScrollPhysics', () {
    test('a reader in the history follows the growing answer', () {
      final proxy = WidgetSizeProxy();
      final physics = _physics(proxy);

      // The answer gained 300px, which pushed the history 300px away from
      // the bottom. The offset follows so the same text stays on screen.
      proxy.reportHeightChange(300);

      final adjusted = _adjust(
        physics,
        _metrics(pixels: 2000, maxScrollExtent: 5000),
        _metrics(pixels: 2000, maxScrollExtent: 5300),
      );

      expect(adjusted, 2300);
    });

    test('a reader who follows the newest message stays at the bottom', () {
      final proxy = WidgetSizeProxy();
      final physics = _physics(proxy);

      proxy.reportHeightChange(300);

      final adjusted = _adjust(
        physics,
        _metrics(pixels: 0, maxScrollExtent: 5000),
        _metrics(pixels: 0, maxScrollExtent: 5300),
      );

      expect(adjusted, 0);
    });

    test('applies one measurement once', () {
      final proxy = WidgetSizeProxy();
      final physics = _physics(proxy);

      final oldPosition = _metrics(pixels: 1000, maxScrollExtent: 5000);
      final newPosition = _metrics(pixels: 1000, maxScrollExtent: 5180);

      proxy.reportHeightChange(180);
      expect(_adjust(physics, oldPosition, newPosition), 1180);

      // The framework asks again on every change of the content or of the
      // viewport dimensions, most of which have nothing to do with the
      // message that was measured. Those must not move the reader.
      expect(_adjust(physics, oldPosition, newPosition), 1000);
      expect(_adjust(physics, oldPosition, newPosition), 1000);
    });

    test('a measurement discarded at the bottom does not come back later',
        () {
      final proxy = WidgetSizeProxy();
      final physics = _physics(proxy);

      // The answer got 180px shorter while the reader was still following it
      // at the bottom, where the offset does not move.
      proxy.reportHeightChange(-180);
      expect(
        _adjust(
          physics,
          _metrics(pixels: 0, maxScrollExtent: 5000),
          _metrics(pixels: 0, maxScrollExtent: 4820),
        ),
        0,
      );

      // The reader then scrolls into the history. The measurement of that
      // earlier layout must not be waiting for them here, or every change of
      // the dimensions would drag them 180px back towards the bottom.
      final inHistory = _metrics(pixels: 1000, maxScrollExtent: 4820);
      expect(_adjust(physics, inHistory, inHistory), 1000);
    });

    test('holds the offset while the dimensions change for another reason',
        () {
      final proxy = WidgetSizeProxy();
      final physics = _physics(proxy);

      // The keyboard went away: the viewport grew and the content did not.
      final before = _metrics(pixels: 1000, maxScrollExtent: 5000);
      final after = _metrics(
        pixels: 1000,
        maxScrollExtent: 4970,
        viewportDimension: 746,
      );

      expect(_adjust(physics, before, after, isScrolling: true), 1000);
    });
  });
}
