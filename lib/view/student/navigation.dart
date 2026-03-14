import 'package:flutter/material.dart';
import 'package:ipresent/view/student/home/presentation/screens/home_screen.dart';
import 'package:ipresent/view/student/profile/presentation/screens/profile_screen.dart';
import 'attendance/presentation/screens/attendance_screen.dart';
import 'excuses/presentation/screens/excuses_screen.dart';

class StudentNavigation extends StatefulWidget {
  const StudentNavigation({super.key});

  @override
  State<StudentNavigation> createState() => _StudentNavigationState();
}

class _StudentNavigationState extends State<StudentNavigation> {
  int _currentIndex = 0;

  final _screens = const [
    StudentHomeScreen(),
    AttendanceScreen(),
    ExcusesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: _screens.length,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(15),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  type: BottomNavigationBarType.fixed,
                  onTap: (i) => setState(() => _currentIndex = i),
                  backgroundColor: Colors.transparent,
                  elevation: 0,

                  selectedItemColor: const Color(0xFF5864D8),
                  unselectedItemColor: Colors.grey,

                  showSelectedLabels: false,
                  showUnselectedLabels: false,
                  iconSize: 35,

                  items: [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.bar_chart_outlined),
                      activeIcon: Icon(Icons.bar_chart_rounded),
                      label: 'Attendance',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.assignment_outlined),
                      activeIcon: Icon(Icons.assignment_rounded),
                      label: 'Excuses',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline_rounded),
                      activeIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.activeIcon});

  final IconData icon;
  final IconData activeIcon;

  @override
  Widget build(BuildContext context) {
    final isActive = DefaultTabController.of(context) != null;
    return Icon(isActive ? activeIcon : icon, size: 30);
  }
}
