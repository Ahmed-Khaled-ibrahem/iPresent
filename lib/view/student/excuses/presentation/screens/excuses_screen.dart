import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/light_theme.dart';
import '../../../widgets/student_widgets.dart';
import '../widgets/excuses_widgets.dart';

class ExcusesScreen extends StatefulWidget {
  const ExcusesScreen({super.key});

  @override
  State<ExcusesScreen> createState() => _ExcusesScreenState();
}

class _ExcusesScreenState extends State<ExcusesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            ExcusesHeader(tabController: _tabController),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const BouncingScrollPhysics(),
                children: [_AbsentClassesTab(), _SubmittedTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AbsentClassesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Mock data for now
    final items = [
      {'code': 'CS101', 'date': 'Today', 'time': '09:00 AM'},
      {'code': 'MATH202', 'date': 'Yesterday', 'time': '12:00 PM'},
    ];

    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No absent classes',
          style: TextStyle(color: kLTextSecondary, fontWeight: FontWeight.w600),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (_, i) => StudentExcuseCard(
        courseCode: items[i]['code']!,
        date: items[i]['date']!,
        time: items[i]['time']!,
        status: StudentBadgeStatus.missing,
        actionLabel: 'Submit Excuse',
        onAction: () {},
      ),
    );
  }
}

class _SubmittedTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Mock data for now
    final items = [
      {
        'code': 'ENG11',
        'date': 'Oct 12',
        'time': '10:00 AM',
        'status': StudentBadgeStatus.approved,
        'comment': 'Accepted. Stay healthy!',
      },
      {
        'code': 'PHY02',
        'date': 'Oct 10',
        'time': '08:30 AM',
        'status': StudentBadgeStatus.underReview,
      },
    ];

    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No submitted excuses',
          style: TextStyle(color: kLTextSecondary, fontWeight: FontWeight.w600),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (_, i) => StudentExcuseCard(
        courseCode: items[i]['code'] as String,
        date: items[i]['date'] as String,
        time: items[i]['time'] as String,
        status: items[i]['status'] as StudentBadgeStatus,
        instructorComment: items[i]['comment'] as String?,
        actionLabel: 'View Details',
        onAction: () {},
      ),
    );
  }
}
