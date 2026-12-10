import 'package:hive/hive.dart';

/// Tracks how often the app has been launched, to decide when asking for a
/// review makes sense.
final class RequestReviewHelper {
  /// The number of times the app has been launched
  int _launchCount = 0;

  /// The last time a review request was made
  DateTime? _lastReviewRequest;

  bool get _isReviewReminderDue =>
      _lastReviewRequest == null ||
      DateTime.now().difference(_lastReviewRequest!) >= Duration(days: 3);

  RequestReviewHelper._internal();

  static final RequestReviewHelper _instance = RequestReviewHelper._internal();

  late final Box<dynamic> _box;

  /// Reads the counters from Hive.
  static Future<RequestReviewHelper> initialize() async {
    final box = await Hive.openBox<dynamic>('reviewBox');

    final storedLaunchCount = box.get('launchCount');
    final storedReviewRequest = box.get('lastReviewRequest');

    // A value of an unexpected type would otherwise abort the startup.
    _instance._launchCount = storedLaunchCount is int ? storedLaunchCount : 0;
    _instance._lastReviewRequest = storedReviewRequest is DateTime ? storedReviewRequest : null;

    _instance._box = box;

    return _instance;
  }

  /// Counts one launch of the app.
  Future<void> incrementCount() async {
    _launchCount++;

    await _save();
  }

  /// Whether a review request should be shown now.
  ///
  /// The timestamp of the request is persisted right away, so a crash cannot
  /// make the prompt reappear on every launch.
  Future<bool> shouldRequestReview() async {
    final shouldRequestReview = _launchCount >= 10 && _isReviewReminderDue;

    if (shouldRequestReview) {
      _lastReviewRequest = DateTime.now();
      await _save();
    }

    return shouldRequestReview;
  }

  Future<void> _save() async {
    await _box.put('launchCount', _launchCount);
    await _box.put('lastReviewRequest', _lastReviewRequest);
  }
}
