import 'package:hive/hive.dart';

import '../../domain/entities/hangout.dart';
import '../../domain/repositories/hangout_repository.dart';

class LocalHangoutRepository implements HangoutRepository {
  LocalHangoutRepository(this._box);

  final Box<Hangout> _box;

  @override
  Future<List<Hangout>> getHangouts() async {
    if (_box.isEmpty) {
      final initial = _seedHangouts();
      await saveHangouts(initial);
      return initial;
    }
    return _box.values.toList();
  }

  @override
  Future<void> saveHangouts(List<Hangout> hangouts) async {
    // A single local box is sufficient for this small, single-user MVP.
    // Production multi-user capacity must be enforced by the backend.
    await _box.clear();
    await _box.putAll({
      for (final hangout in hangouts) hangout.id: hangout,
    });
  }

  List<Hangout> _seedHangouts() {
    final now = DateTime.now();
    return [
      Hangout(
        id: 'seed-1',
        title: 'Chai & catch-up',
        place: 'The campus canteen',
        startsAt: now.add(const Duration(minutes: 25)),
        capacity: 6,
        attendeeIds: const ['friend-1', 'friend-2', 'friend-3'],
      ),
      Hangout(
        id: 'seed-2',
        title: 'Sunset badminton',
        place: 'Sports court',
        startsAt: now.add(const Duration(minutes: 70)),
        capacity: 8,
        attendeeIds: const [
          'friend-4',
          'friend-5',
          'friend-6',
          'friend-7',
          'friend-8',
          'friend-9',
        ],
      ),
      Hangout(
        id: 'seed-3',
        title: 'Quiet study sprint',
        place: 'Library, second floor',
        startsAt: now.add(const Duration(hours: 2)),
        capacity: 4,
        attendeeIds: const ['friend-10'],
      ),
    ];
  }
}
