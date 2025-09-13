import 'package:course_app/core/models/user_model.dart';
import 'package:course_app/features/auth/data/auth_repository.dart';
import 'package:course_app/features/student/presentation/screens/student_dashboard.dart';
import 'package:course_app/features/teacher/presentation/screens/teacher_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';


class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }

        return FutureBuilder<UserModel?>(
          future: ref.read(authRepositoryProvider).getUserData(user.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _SplashLoadingScreen();
            }

            final userData = snapshot.data;
            if (userData == null) {
              return const LoginScreen();
            }

            return userData.role == UserRole.student
                ? const StudentDashboard()
                : const TeacherDashboard();
          },
        );
      },
      loading: () => const _SplashLoadingScreen(),
      error: (error, stack) => const LoginScreen(),
    );
  }
}

class _SplashLoadingScreen extends StatelessWidget {
  const _SplashLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school,
                size: 80,
                color: Colors.white,
              ),
              SizedBox(height: 24),
              Text(
                'Sultan Academy',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 48),
              CircularProgressIndicator(
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
