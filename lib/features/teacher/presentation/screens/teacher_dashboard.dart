import 'package:course_app/core/router/app_router.dart';
import 'package:course_app/features/teacher/presentation/screens/mark_attendance_screen.dart';
import 'package:course_app/features/teacher/presentation/screens/student_overview_screen.dart';
import 'package:course_app/features/teacher/presentation/screens/students_list_screen.dart';
import 'package:course_app/features/common/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/presentation/widgets/custom_app_bar.dart';
import '../../../common/presentation/widgets/custom_drawer.dart';
import '../../../common/presentation/widgets/bottom_nav_bar.dart';
import '../widgets/student_list_card.dart';
import '../widgets/attendance_management_card.dart';
import '../widgets/quiz_management_card.dart';
import '../widgets/document_sharing_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/students_provider.dart';

class TeacherDashboard extends ConsumerStatefulWidget {
  const TeacherDashboard({super.key});

  @override
  ConsumerState<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends ConsumerState<TeacherDashboard> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load students when dashboard initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(studentsControllerProvider.notifier).loadStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Teacher Dashboard', actions: []),
      drawer: const CustomDrawer(),
      body: authState.when(
        data: (user) => _buildBody(user?.uid),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildBody(null),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        useInternalNavigation:
            false, // Disable internal navigation for dashboard
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildBody(String? uid) {
    switch (_currentIndex) {
      case 0:
        return _buildDashboard(uid);
      case 1:
        return const StudentsListScreen();
      case 2:
        return const ProfileScreen();
      default:
        return _buildDashboard(uid);
    }
  }

  Widget _buildDashboard(String? uid) {
    if (uid == null) {
      return const Center(child: Text('Please log in'));
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(userDataProvider(uid));
        ref.read(studentsControllerProvider.notifier).loadStudents();
        await Future.delayed(const Duration(seconds: 1));
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer(
              builder: (context, ref, child) {
                return ref
                    .watch(userDataProvider(uid))
                    .when(
                      data: (userData) => Text(
                        'Good morning, ${userData?.name ?? 'Teacher'}!',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      loading: () => Text(
                        'Good morning, Teacher!',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      error: (error, stack) => Text(
                        'Good morning, Teacher!',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your classes and students',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            StudentListCard(
              classId: 'class_001', // Replace with actual class ID
              className: 'Mathematics', // Replace with actual class name
            ),
            const SizedBox(height: 16),
            const AttendanceManagementCard(),
            const SizedBox(height: 16),
            const QuizManagementCard(),
            const SizedBox(height: 16),
            const DocumentSharingCard(),
          ],
        ),
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    if (_currentIndex == 0) {
      return FloatingActionButton.extended(
        onPressed: () {
          _showQuickActionsModal();
        },
        icon: const Icon(Icons.add),
        label: const Text('Quick Actions'),
      );
    }
    return null;
  }

  void _showQuickActionsModal() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Student Overview'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StudentOverviewScreen(
                      classId: 'class_001',
                      className: 'Computer Science - Grade 10',
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text('Create Quiz'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRouter.createQuiz);
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Share Document'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to share document
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Mark Attendance'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MarkAttendanceScreen(
                      classId: 'class_001',
                      className: 'Computer Science - Grade 10',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
