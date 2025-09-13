import 'package:course_app/features/admin/presentation/widgets/admin_stats_card.dart';
import 'package:flutter/material.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/student/presentation/screens/student_dashboard.dart';
import '../../features/student/presentation/screens/student_profile_screen.dart';
import '../../features/student/presentation/screens/attendance_status_screen.dart';
import '../../features/student/presentation/screens/take_quiz_screen.dart';
import '../../features/teacher/presentation/screens/teacher_dashboard.dart';
import '../../features/teacher/presentation/screens/mark_attendance_screen.dart';
import '../../features/teacher/presentation/screens/student_overview_screen.dart';
import '../../features/teacher/presentation/screens/students_list_screen.dart';
import '../../features/teacher/presentation/screens/create_quiz_screen.dart';
import '../../features/teacher/presentation/screens/quiz_results_screen.dart';
import '../../features/common/presentation/screens/profile_screen.dart';
import '../../features/common/presentation/screens/documents_screen.dart';


class AppRouter {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String studentDashboard = '/student-dashboard';
  static const String studentProfile = '/student-profile';
  static const String attendanceStatus = '/attendance-status';
  static const String teacherDashboard = '/teacher-dashboard';
  static const String adminDashboard = '/admin-dashboard';
  static const String markAttendance = '/mark-attendance';
  static const String studentOverview = '/student-overview';
  static const String studentsList = '/students-list';
  static const String createQuiz = '/create-quiz';
  static const String takeQuiz = '/take-quiz';
  static const String quizResults = '/quiz-results';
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
      case studentProfile:
        return MaterialPageRoute(builder: (_) => const StudentProfileScreen());
      case attendanceStatus:
        return MaterialPageRoute(builder: (_) => const AttendanceStatusScreen());
      case teacherDashboard:
        return MaterialPageRoute(builder: (_) => const TeacherDashboard());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminStatsCard());
      case markAttendance:
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          builder: (_) => MarkAttendanceScreen(
            classId: args?['classId'] ?? 'class_001',
            className: args?['className'] ?? 'Default Class',
          ),
        );
      case studentOverview:
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          builder: (_) => StudentOverviewScreen(
            classId: args?['classId'] ?? 'class_001',
            className: args?['className'] ?? 'Default Class',
          ),
        );
      case createQuiz:
        return MaterialPageRoute(builder: (_) => const CreateQuizScreen());
      case takeQuiz:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => TakeQuizScreen(
            quiz: args?['quiz'] ?? {},
          ),
        );
      case quizResults:
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          builder: (_) => QuizResultsScreen(
            quizId: args?['quizId'] ?? '',
            quizTitle: args?['quizTitle'] ?? 'Quiz Results',
          ),
        );
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case documents:
        return MaterialPageRoute(builder: (_) => const DocumentsScreen());
      case studentsList:
        return MaterialPageRoute(builder: (_) => const StudentsListScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
    }
  }
}



