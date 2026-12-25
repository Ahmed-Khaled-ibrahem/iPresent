import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/services/notification_service.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/providers/excuses_provider.dart';
import 'package:ipresent/providers/profile.dart';
import 'home/presentation/screens/home_screen.dart';
import 'profile/presentation/screens/profile_screen.dart';
import 'courses/presentation/screens/courses_screen.dart';
import 'excuses/presentation/screens/teacher_excuses_screen.dart';

class TeacherNavigation extends ConsumerStatefulWidget {
  const TeacherNavigation({super.key});

  @override
  ConsumerState<TeacherNavigation> createState() => _TeacherNavigationState();
}

class _TeacherNavigationState extends ConsumerState<TeacherNavigation> {
  int _currentIndex = 0;

  final _screens = const [
    TeacherHomeScreen(),
    TeacherCoursesScreen(),
    TeacherExcusesScreen(),
    TeacherProfileScreen(),
  ];

  bool _showExcuseBadge = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    if (profile?.id != null) {
      ref.listen(pendingExcusesProvider(profile!.id), (previous, next) {
        if (next.hasValue && previous?.hasValue == true) {
          final newCount = next.value!.length;
          final oldCount = previous!.value!.length;
          if (newCount > oldCount) {
            NotificationService.showLocalNotification(
              id: DateTime.now().millisecondsSinceEpoch ~/ 1000 % 100000,
              title: 'New Student Excuse',
              body: 'A student has submitted a new excuse for review.',
            );
            if (_currentIndex != 2) {
               WidgetsBinding.instance.addPostFrameCallback((_) {
                 if (mounted) setState(() => _showExcuseBadge = true);
               });
            }
          }
        }
      });
    }

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kLSurface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isSelected: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.book_rounded,
                  label: 'Courses',
                  isSelected: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _NavItem(
                  icon: Icons.chrome_reader_mode_sharp,
                  label: 'Excuses',
                  isSelected: _currentIndex == 2,
                  showBadge: _showExcuseBadge,
                  onTap: () => setState(() {
                     _currentIndex = 2;
                     _showExcuseBadge = false;
                  }),
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  isSelected: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool showBadge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.showBadge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: isSelected ? kPrimary : kLTextSecondary,
                  size: 24,
                ),
                if (showBadge)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: kDanger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: kPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
