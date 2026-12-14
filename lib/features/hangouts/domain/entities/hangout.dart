class Hangout {
  const Hangout({
    required this.id,
    required this.title,
    required this.place,
    required this.startsAt,
    required this.capacity,
    this.attendeeIds = const [],
    this.createdAt,
  });

  final String id;
  final String title;
  final String place;
  final DateTime startsAt;
  final int capacity;
  final List<String> attendeeIds;
  final DateTime? createdAt;

  int get spotsLeft => capacity - attendeeIds.length;
  bool get isFull => spotsLeft <= 0;
  bool hasJoined(String userId) => attendeeIds.contains(userId);

  Hangout copyWith({List<String>? attendeeIds}) => Hangout(
        id: id,
        title: title,
        place: place,
        startsAt: startsAt,
        capacity: capacity,
        attendeeIds: attendeeIds ?? this.attendeeIds,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'place': place,
        'startsAt': startsAt.toIso8601String(),
        'capacity': capacity,
        'attendeeIds': attendeeIds,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Hangout.fromJson(Map<String, dynamic> json) => Hangout(
        id: json['id'] as String,
        title: json['title'] as String,
        place: json['place'] as String,
        startsAt: DateTime.parse(json['startsAt'] as String),
        capacity: json['capacity'] as int,
        attendeeIds: List<String>.from(json['attendeeIds'] as List? ?? []),
        createdAt: json['createdAt'] == null
            ? null
            : DateTime.parse(json['createdAt'] as String),
      );
}
