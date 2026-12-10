import 'package:get/get.dart';

import '../controllers/course_controller.dart';
import '../data/course_repository.dart';
import '../data/models/course.dart';
import '../pages/course_detail_page.dart';
import '../pages/course_list_page.dart';
import '../pages/lesson_player_page.dart';

class LessonPageArguments {
  const LessonPageArguments({required this.course, required this.lessonIndex});

  final Course course;
  final int lessonIndex;
}

class AppRoutes {
  static const home = '/';
  static const course = '/course';
  static const lesson = '/lesson';

  static final pages = <GetPage<void>>[
    GetPage<void>(name: home, page: () => const CourseListPage()),
    GetPage<void>(
      name: course,
      page: () => CourseDetailPage(course: Get.arguments as Course),
    ),
    GetPage<void>(
      name: lesson,
      page: () =>
          LessonPlayerPage(arguments: Get.arguments as LessonPageArguments),
    ),
  ];

  static Bindings get initialBindings => BindingsBuilder(() {
    Get.lazyPut<CourseController>(() => CourseController(CourseRepository()));
  });
}
