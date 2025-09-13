import 'package:course_app/features/auth/presentation/screens/login_screen.dart';
import 'package:course_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:course_app/features/common/presentation/screens/documents_screen.dart';
import 'package:course_app/features/common/presentation/screens/profile_screen.dart';
import 'package:course_app/features/student/presentation/screens/student_dashboard.dart';
import 'package:course_app/features/teacher/presentation/screens/teacher_dashboard.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String studentDashboard = '/student-dashboard';
  static const String teacherDashboard = '/teacher-dashboard';
  static const String profile = '/profile';
  static const String documents = '/documents';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case studentDashboard:
        return MaterialPageRoute(builder: (_) => const StudentDashboard());
      case teacherDashboard:
        return MaterialPageRoute(builder: (_) => const TeacherDashboard());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case documents:
        return MaterialPageRoute(builder: (_) => const DocumentsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
