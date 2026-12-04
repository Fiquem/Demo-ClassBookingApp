class ClassOffering {
  const ClassOffering({
    required this.id,
    required this.name,
    required this.startsAt,
  });

  factory ClassOffering.fromJson(Map<String, dynamic> json) {
    return ClassOffering(
      id: json['id'] as String,
      name: json['name'] as String,
      startsAt: DateTime.parse(json['startsAt'] as String),
    );
  }

  final String id;
  final String name;
  final DateTime startsAt;

  DateTime get date => DateTime(startsAt.year, startsAt.month, startsAt.day);

  String get time {
    final hour = startsAt.hour % 12 == 0 ? 12 : startsAt.hour % 12;
    final minute = startsAt.minute.toString().padLeft(2, '0');
    final period = startsAt.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String get dateLabel => '${date.day}/${date.month}/${date.year}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'startsAt': startsAt.toIso8601String(),
  };

  @override
  bool operator ==(Object other) {
    return other is ClassOffering && id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}
