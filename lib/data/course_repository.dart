import 'dart:convert';

import 'package:flutter/services.dart';

import 'models/course.dart';

class CourseRepository {
  Future<List<Course>> getCourses() async {
    final jsonString = await rootBundle.loadString('assets/data/courses.json');
    final decoded = jsonDecode(jsonString) as List<dynamic>;

    return decoded
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
