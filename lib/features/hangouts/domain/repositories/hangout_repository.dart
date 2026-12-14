import '../entities/hangout.dart';

abstract interface class HangoutRepository {
  Future<List<Hangout>> getHangouts();
  Future<void> saveHangouts(List<Hangout> hangouts);
}
