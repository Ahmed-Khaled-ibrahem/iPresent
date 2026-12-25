import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/core/services/notification_service.dart';
import 'package:ipresent/models/attendance_model.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/profile.dart';
import 'package:flutter/services.dart';
import '../../core/theme/light_theme.dart';
import 'attendance/presentation/screens/attendance_screen.dart';
import 'excuses/presentation/screens/excuses_screen.dart';
import 'home/presentation/screens/home_screen.dart';
import 'profile/presentation/screens/profile_screen.dart';

class StudentNavigation extends ConsumerStatefulWidget {
  const StudentNavigation({super.key});

  @override
  ConsumerState<StudentNavigation> createState() => _StudentNavigationState();
}

class _StudentNavigationState extends ConsumerState<StudentNavigation> {
  int _currentIndex = 0;

  final _screens = const [
    StudentHomeScreen(),
    AttendanceScreen(),
    ExcusesScreen(),
    ProfileScreen(),
  ];

  bool _showExcuseBadge = false;
  final Map<String, ExcuseStatus> _previousExcuseStatuses = {};

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    if (profile?.levelCode != null) {
      ref.listen(coursesByLevelStreamProvider(profile!.levelCode!), (previous, next) {
        if (next.hasValue && previous?.hasValue == true) {
          bool hasUpdate = false;
          for (var course in next.value!) {
            for (var session in course.sessions) {
              final records = session.attendance.where((a) => a.userId == profile.id);
              if (records.isNotEmpty) {
                 final record = records.first;
                 final key = '${course.id}_${session.id}';
                 final prevStatus = _previousExcuseStatuses[key];
                 
                 if (prevStatus == ExcuseStatus.underReview && 
                     (record.excuseStatus == ExcuseStatus.approved || record.excuseStatus == ExcuseStatus.rejected)) {
                     hasUpdate = true;
                     NotificationService.showLocalNotification(
                       id: DateTime.now().millisecondsSinceEpoch ~/ 1000 % 100000,
                       title: 'Excuse Update',
                       body: 'Your excuse for ${course.name} has been ${record.excuseStatus.name}.',
                     );
                 }
                 _previousExcuseStatuses[key] = record.excuseStatus;
              }
            }
          }
          if (hasUpdate && _currentIndex != 2) {
             WidgetsBinding.instance.addPostFrameCallback((_) {
               if (mounted) setState(() => _showExcuseBadge = true);
             });
          }
        } else if (next.hasValue && previous?.hasValue != true) {
           for (var course in next.value!) {
              for (var session in course.sessions) {
                 final records = session.attendance.where((a) => a.userId == profile.id);
                 if (records.isNotEmpty) {
                   final record = records.first;
                   _previousExcuseStatuses['${course.id}_${session.id}'] = record.excuseStatus;
                 }
              }
           }
        }
      });
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    icon: Icons.bar_chart_rounded,
                    label: 'Attendance',
                    isSelected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                  _NavItem(
                    icon: Icons.assignment_rounded,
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
