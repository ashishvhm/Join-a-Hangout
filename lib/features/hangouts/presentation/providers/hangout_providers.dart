import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../data/repositories/local_hangout_repository.dart';
import '../../domain/entities/hangout.dart';
import '../../domain/repositories/hangout_repository.dart';
import '../../domain/usecases/hangout_rules.dart';

final hangoutBoxProvider = Provider<Box<Hangout>>((ref) {
  throw UnimplementedError('Override hangoutBoxProvider in main/test.');
});

final hangoutRepositoryProvider = Provider<HangoutRepository>((ref) {
  return LocalHangoutRepository(ref.watch(hangoutBoxProvider));
});

final hangoutsProvider =
    StateNotifierProvider<HangoutsController, AsyncValue<List<Hangout>>>((ref) {
  return HangoutsController(ref.watch(hangoutRepositoryProvider));
});

class HangoutsController extends StateNotifier<AsyncValue<List<Hangout>>> {
  HangoutsController(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  final HangoutRepository _repository;

  Future<void> _load() async {
    try {
      final hangouts = await _repository.getHangouts();
      state = AsyncValue.data(_sort(hangouts));
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  List<Hangout> _sort(List<Hangout> items) {
    final result = [...items]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return result;
  }

  Future<void> create({
    required String title,
    required String place,
    required DateTime startsAt,
    required int capacity,
  }) async {
    final current = state.valueOrNull ?? await _repository.getHangouts();
    final hangout = Hangout(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      place: place.trim(),
      startsAt: startsAt,
      capacity: capacity,
      createdAt: DateTime.now(),
    );
    await _commit(_sort([hangout, ...current]));
  }

  Future<void> join(String hangoutId) async {
    final current = state.valueOrNull ?? await _repository.getHangouts();
    final updated = current.map((hangout) {
      if (hangout.id != hangoutId) return hangout;
      return HangoutRules.join(hangout, HangoutRules.currentUserId);
    }).toList();
    await _commit(_sort(updated));
  }

  Future<void> leave(String hangoutId) async {
    final current = state.valueOrNull ?? await _repository.getHangouts();
    final updated = current
        .map((hangout) => hangout.id == hangoutId
            ? HangoutRules.leave(hangout, HangoutRules.currentUserId)
            : hangout)
        .toList();
    await _commit(_sort(updated));
  }

  Future<void> _commit(List<Hangout> updated) async {
    final previous = state;
    state = AsyncValue.data(updated);
    try {
      await _repository.saveHangouts(updated);
    } catch (error, stack) {
      state = previous;
      state = AsyncValue.error(error, stack);
      rethrow;
    }
  }
}
