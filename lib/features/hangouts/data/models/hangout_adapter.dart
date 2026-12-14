import 'package:hive/hive.dart';

import '../../domain/entities/hangout.dart';

/// Manual adapter keeps this take-home self-contained (no build_runner needed).
class HangoutAdapter extends TypeAdapter<Hangout> {
  @override
  final int typeId = 1;

  @override
  Hangout read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return Hangout(
      id: fields[0] as String,
      title: fields[1] as String,
      place: fields[2] as String,
      startsAt: DateTime.parse(fields[3] as String),
      capacity: fields[4] as int,
      attendeeIds: List<String>.from(fields[5] as List),
      createdAt: fields[6] == null
          ? null
          : DateTime.parse(fields[6] as String),
    );
  }

  @override
  void write(BinaryWriter writer, Hangout obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.place)
      ..writeByte(3)
      ..write(obj.startsAt.toIso8601String())
      ..writeByte(4)
      ..write(obj.capacity)
      ..writeByte(5)
      ..write(obj.attendeeIds)
      ..writeByte(6)
      ..write(obj.createdAt?.toIso8601String());
  }
}
