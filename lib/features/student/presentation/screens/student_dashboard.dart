import 'package:course_app/features/common/presentation/screens/documents_screen.dart';
import 'package:course_app/features/common/presentation/widgets/bottom_nav_bar.dart';
import 'package:course_app/features/student/presentation/screens/student_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/presentation/widgets/custom_drawer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/attendance_card.dart';
import '../widgets/quiz_card.dart';
import '../widgets/upcoming_classes_card.dart';
import '../widgets/recent_documents_card.dart';

class StudentDashboard extends ConsumerStatefulWidget {
  const StudentDashboard({super.key});

  @override
  ConsumerState<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends ConsumerState<StudentDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.school, color: Colors.indigo),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Student Dashboard',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  // Show notifications
                },
                icon: const Icon(Icons.notifications_outlined),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Profile'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'attendance',
                child: ListTile(
                  leading: Icon(Icons.check_circle),
                  title: Text('Attendance Status'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  Navigator.pushNamed(context, '/student-profile');
                  break;
                case 'attendance':
                  Navigator.pushNamed(context, '/attendance-status');
                  break;
                case 'settings':
                  // Navigate to settings
                  break;
                case 'logout':
                  ref.read(authControllerProvider.notifier).signOut();
                  break;
              }
            },
          ),
        ],
      ),
      drawer: const CustomDrawer(),
      body: _buildBody(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        useInternalNavigation: false, // Keep consistent with teacher dashboard
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const DocumentsScreen();
      case 2:
        return const StudentProfileScreen();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const Center(child: Text('Not logged in'));
        }

        return ref
            .watch(userDataProvider(user.uid))
            .when(
              data: (userData) {
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(userDataProvider(user.uid));
                    await Future.delayed(const Duration(seconds: 1));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${userData?.name ?? 'Student'}!',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          userData?.email ??
                              'Here\'s what\'s happening in your courses',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/attendance-status');
                          },
                          child: const AttendanceCard(),
                        ),
                        const SizedBox(height: 16),
                        const QuizCard(),
                        const SizedBox(height: 16),
                        const UpcomingClassesCard(),
                        const SizedBox(height: 16),
                        const RecentDocumentsCard(),
                        const SizedBox(height: 100), // Extra space for bottom navigation
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(userDataProvider(user.uid));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back!',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Here\'s what\'s happening in your courses',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/attendance-status');
                        },
                        child: const AttendanceCard(),
                      ),
                      const SizedBox(height: 16),
                      const QuizCard(),
                      const SizedBox(height: 16),
                      const UpcomingClassesCard(),
                      const SizedBox(height: 16),
                      const RecentDocumentsCard(),
                      const SizedBox(height: 100), // Extra space for bottom navigation
                    ],
                  ),
                ),
              ),
            );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          const Center(child: Text('Authentication error')),
    );
  }
}



