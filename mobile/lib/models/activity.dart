class Activity {
  final String id;
  final String title;
  final String category;
  final String location;
  final double distanceKm;
  final double price;
  final String duration;
  final String description;
  final List<int> days;

  const Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.distanceKm,
    required this.price,
    required this.duration,
    required this.description,
    required this.days,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      duration: json['duration'] as String,
      description: json['description'] as String,
      days: (json['days'] as List).map((d) => d as int).toList(),
    );
  }
}

class HistoryEntry {
  final String id;
  final DateTime visitedAt;
  final Activity activity;

  const HistoryEntry({required this.id, required this.visitedAt, required this.activity});

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] as String,
      visitedAt: DateTime.parse(json['visitedAt'] as String),
      activity: Activity.fromJson(json['activity'] as Map<String, dynamic>),
    );
  }
}
