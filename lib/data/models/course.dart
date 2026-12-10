import 'lesson.dart';

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.summary,
    required this.description,
    required this.lessons,
  });

  final String id;
  final String title;
  final String summary;
  final String description;
  final List<Lesson> lessons;

  factory Course.fromJson(Map<String, dynamic> json) {
    final rawLessons = json['lessons'] as List<dynamic>? ?? const [];

    return Course(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      description: json['description'] as String,
      lessons: rawLessons
          .map((lesson) => Lesson.fromJson(lesson as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
