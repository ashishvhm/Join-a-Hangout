import 'package:flutter_test/flutter_test.dart';
import 'package:praigo_hangouts/features/hangouts/domain/entities/hangout.dart';
import 'package:praigo_hangouts/features/hangouts/domain/usecases/hangout_rules.dart';

void main() {
  group('HangoutRules.join', () {
    final available = Hangout(
      id: '1',
      title: 'Chai',
      place: 'Canteen',
      startsAt: DateTime(2026, 12, 15, 10),
      capacity: 3,
      attendeeIds: const ['friend-1'],
    );

    test('adds the user and decreases spots left', () {
      final joined = HangoutRules.join(available, 'user-1');
      expect(joined.attendeeIds, contains('user-1'));
      expect(joined.spotsLeft, 1);
      expect(available.spotsLeft, 2, reason: 'Original entity stays immutable.');
    });

    test('does not allow joining a full hangout', () {
      final full = available.copyWith(attendeeIds: ['a', 'b', 'c']);
      expect(
        () => HangoutRules.join(full, 'user-1'),
        throwsA(isA<StateError>()),
      );
    });

    test('does not allow joining twice', () {
      final alreadyJoined = available.copyWith(attendeeIds: ['friend-1', 'user-1']);
      expect(
        () => HangoutRules.join(alreadyJoined, 'user-1'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('HangoutRules.leave', () {
    test('removes the user and restores a spot', () {
      final hangout = Hangout(
        id: '2',
        title: 'Study',
        place: 'Library',
        startsAt: DateTime(2026, 12, 15, 11),
        capacity: 4,
        attendeeIds: const ['user-1', 'friend-1'],
      );
      final left = HangoutRules.leave(hangout, 'user-1');
      expect(left.attendeeIds, ['friend-1']);
      expect(left.spotsLeft, 3);
    });

    test('leaving when not joined is a no-op', () {
      final hangout = Hangout(
        id: '3',
        title: 'Game',
        place: 'Court',
        startsAt: DateTime(2026, 12, 15, 12),
        capacity: 4,
      );
      expect(HangoutRules.leave(hangout, 'user-1').attendeeIds, isEmpty);
    });
  });
}
