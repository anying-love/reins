import 'package:flutter/material.dart';

/// The height the newest message gained or lost since the scroll offset was
/// last corrected.
///
/// One measurement belongs to one correction. The framework asks the physics
/// for a new offset on every change of the content or of the viewport
/// dimensions, while the message changes its height only when it is written
/// or rendered again, so the two happen at very different rates. A
/// measurement that is handed out twice moves the reader away from the place
/// they scrolled to.
class WidgetSizeProxy {
  double _deltaHeight = 0.0;

  /// Records that the newest message changed its height by [delta].
  ///
  /// Several changes can land in the same frame, because the viewport lays
  /// its slivers out more than once when an offset was corrected, so the
  /// reports add up into the single change the next correction has to make
  /// up for.
  void reportHeightChange(double delta) {
    _deltaHeight += delta;
  }

  /// Returns the recorded change and forgets it.
  double takeHeightChange() {
    final delta = _deltaHeight;
    _deltaHeight = 0.0;
    return delta;
  }
}

/// Keeps the text the reader is looking at on screen while the newest message
/// grows or shrinks underneath it.
///
/// The list is reversed, so the newest message sits at the offset zero and
/// the history extends towards larger offsets. When that message changes its
/// height, the whole history shifts by the same amount and the offset has to
/// follow, or the reader watches the text slide away.
class RetainedPositionScrollPhysics extends ScrollPhysics {
  const RetainedPositionScrollPhysics({
    super.parent,
    required this.widgetSizeProxy,
  });

  /// How close to the newest message the reader has to be to count as
  /// following it rather than reading the history.
  ///
  /// A reader who follows the answer stays at the offset zero while it is
  /// written; anything past this distance is a place in the history that was
  /// chosen on purpose and has to be held.
  static const double _followBottomThreshold = 44.0;

  final WidgetSizeProxy widgetSizeProxy;

  @override
  ScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return RetainedPositionScrollPhysics(
      parent: ancestor,
      widgetSizeProxy: widgetSizeProxy,
    );
  }

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) {
    final adjustPosition = super.adjustPositionForNewDimensions(
      oldPosition: oldPosition,
      newPosition: newPosition,
      isScrolling: isScrolling,
      velocity: velocity,
    );

    // Taken before the threshold decides anything. A correction that ends up
    // being thrown away has still used the measurement up, and leaving it
    // behind would hand it to whichever correction comes next.
    final deltaHeight = widgetSizeProxy.takeHeightChange();

    if (adjustPosition <= _followBottomThreshold) {
      // The reader follows the newest message, which grows towards the
      // history. The offset stays where it is.
      return adjustPosition;
    }

    // The reader is somewhere in the history. The newest message changing its
    // height by [deltaHeight] moved the history by the same amount, so the
    // offset follows it and the same text stays on screen.
    return adjustPosition + deltaHeight;
  }
}
