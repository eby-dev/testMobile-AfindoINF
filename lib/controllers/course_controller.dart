import 'package:get/get.dart';

import '../data/course_repository.dart';
import '../data/models/course.dart';

class CourseController extends GetxController {
  CourseController(this._repository);

  final CourseRepository _repository;

  final courses = <Course>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onReady() {
    super.onReady();
    loadCourses();
  }

  Future<void> loadCourses() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _repository.getCourses();
      courses.assignAll(result);
    } catch (_) {
      errorMessage.value = 'Data course belum dapat dimuat. Coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }
}
