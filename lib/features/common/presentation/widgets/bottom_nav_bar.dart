import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class CustomBottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool useInternalNavigation;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.useInternalNavigation = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    return authState.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        
        return ref.watch(userDataProvider(user.uid)).when(
          data: (userData) {
            final isTeacher = userData?.role == 'teacher';
            
            return BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) {
                if (useInternalNavigation) {
                  _handleNavigation(context, index, isTeacher);
                }
                onTap(index);
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Theme.of(context).primaryColor,
              unselectedItemColor: Colors.grey,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.folder),
                  label: isTeacher ? 'Students' : 'Documents',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            );
          },
          loading: () => BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.folder),
                label: 'Documents',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
          error: (_, __) => BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.folder),
                label: 'Documents',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _handleNavigation(BuildContext context, int index, bool isTeacher) {
    switch (index) {
      case 0:
        // Dashboard - handled by parent widget
        break;
      case 1:
        if (isTeacher) {
          Navigator.pushNamed(context, '/students-list');
        } else {
          Navigator.pushNamed(context, '/documents');
        }
        break;
      case 2:
        if (isTeacher) {
          Navigator.pushNamed(context, '/profile');
        } else {
          Navigator.pushNamed(context, '/student-profile');
        }
        break;
    }
  }
}


