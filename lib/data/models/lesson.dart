class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.videoId,
    required this.sourceUrl,
  });

  final String id;
  final String title;
  final String videoId;
  final String sourceUrl;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String,
      videoId: json['videoId'] as String,
      sourceUrl: json['sourceUrl'] as String,
    );
  }
}
