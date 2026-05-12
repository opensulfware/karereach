import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:karereach/app/core/theme.dart';
import 'package:karereach/app/presentation/screens/home/home_dashboard_screen.dart';
import 'package:karereach/app/presentation/screens/home/profile_screen.dart';
import 'package:karereach/app/presentation/screens/consultation/new_consultation_screen.dart';
import 'package:karereach/app/presentation/screens/consultation/history_screen.dart';

/// Bottom navigation index provider
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

/// Home shell with bottom navigation
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static final List<Widget> _screens = [
    const HomeDashboardScreen(),
    const NewConsultationScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          ref.read(bottomNavIndexProvider.notifier).state = index;
        },
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.accent.withValues(alpha: 0.2),
        elevation: 8,
        height: 70,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'New',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
