import 'package:flutter_test/flutter_test.dart';
import 'package:reins/Providers/chat_provider.dart';

void main() {
  group('streamUpdateIntervalFor', () {
    test('a short answer keeps the fastest interval', () {
      expect(
        ChatProvider.streamUpdateIntervalFor(0),
        const Duration(milliseconds: 50),
      );
      expect(
        ChatProvider.streamUpdateIntervalFor(2000),
        const Duration(milliseconds: 50),
      );
    });

    test('a long answer is capped at the slowest interval', () {
      expect(
        ChatProvider.streamUpdateIntervalFor(20000),
        const Duration(milliseconds: 150),
      );
      expect(
        ChatProvider.streamUpdateIntervalFor(50000),
        const Duration(milliseconds: 150),
      );
    });

    test('the interval grows with the length of the answer', () {
      // Midway between the two bounds, the interval is midway too.
      expect(
        ChatProvider.streamUpdateIntervalFor(11000),
        const Duration(milliseconds: 100),
      );
    });
  });
}
