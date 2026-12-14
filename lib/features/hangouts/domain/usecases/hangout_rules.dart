import '../entities/hangout.dart';

class HangoutRules {
  static const currentUserId = 'local-user';

  /// Returns an updated hangout, or throws [StateError] when joining is invalid.
  static Hangout join(Hangout hangout, String userId) {
    if (hangout.hasJoined(userId)) {
      throw StateError('You have already joined this hangout.');
    }
    if (hangout.isFull) {
      throw StateError('This hangout is already full.');
    }
    return hangout.copyWith(
      attendeeIds: [...hangout.attendeeIds, userId],
    );
  }

  /// Leaving a hangout the user has not joined is a no-op.
  static Hangout leave(Hangout hangout, String userId) {
    if (!hangout.hasJoined(userId)) return hangout;
    return hangout.copyWith(
      attendeeIds: hangout.attendeeIds.where((id) => id != userId).toList(),
    );
  }
}
