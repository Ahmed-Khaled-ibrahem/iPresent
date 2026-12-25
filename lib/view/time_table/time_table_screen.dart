import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/models/profile.dart';
import 'package:ipresent/models/course_model.dart';
import 'package:ipresent/models/session.dart';
import 'package:ipresent/providers/courses_provider.dart';
import 'package:ipresent/providers/profile.dart';

class TimeTableScreen extends ConsumerStatefulWidget {
  const TimeTableScreen({super.key});

  @override
  ConsumerState<TimeTableScreen> createState() => _TimeTableScreenState();
}

class _TimeTableScreenState extends ConsumerState<TimeTableScreen> {
  late DateTime _currentWeekStart;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    int daysFromSunday = now.weekday == DateTime.sunday ? 0 : now.weekday;
    _currentWeekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: daysFromSunday));
  }

  void _previousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    AsyncValue<List<Course>> coursesAsync;
    if (profile.role == UserRole.instructor) {
      coursesAsync = ref.watch(instructorCoursesProvider(profile.id));
    } else if (profile.levelCode != null && profile.levelCode!.isNotEmpty) {
      coursesAsync = ref.watch(
        coursesByLevelStreamProvider(profile.levelCode!),
      );
    } else {
      coursesAsync = const AsyncValue.data([]);
    }

    final currentWeekEnd = _currentWeekStart.add(const Duration(days: 6));
    final weekTitle =
        "${DateFormat('MMM d').format(_currentWeekStart)} - ${DateFormat('MMM d, yyyy').format(currentWeekEnd)}";

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: Column(
          children: [
            _buildHeader(context, weekTitle),
            Expanded(
              child: coursesAsync.when(
                data: (courses) {
                  Map<DateTime, List<(Course, Session)>> daysMap = {};
                  for (int i = 0; i < 7; i++) {
                    daysMap[_currentWeekStart.add(Duration(days: i))] = [];
                  }

                  for (var course in courses) {
                    for (var session in course.sessions) {
                      // Filter for students: only show relevant sections
                      if (profile.role == UserRole.student) {
                        final studentSections = profile.sectionNames;
                        if (session.section.isNotEmpty &&
                            !studentSections.contains(session.section)) {
                          continue;
                        }
                      }

                      // Check if session falls within the current week
                      if (session.startTime.isAfter(
                            _currentWeekStart.subtract(
                              const Duration(seconds: 1),
                            ),
                          ) &&
                          session.startTime.isBefore(
                            _currentWeekStart.add(const Duration(days: 7)),
                          )) {
                        DateTime dayOfSession = DateTime(
                          session.startTime.year,
                          session.startTime.month,
                          session.startTime.day,
                        );
                        if (daysMap.containsKey(dayOfSession)) {
                          daysMap[dayOfSession]!.add((course, session));
                        }
                      }
                    }
                  }

                  final daysEntries = daysMap.entries
                      .where((e) => e.value.isNotEmpty)
                      .toList();
                  for (var entry in daysEntries) {
                    entry.value.sort(
                      (a, b) => a.$2.startTime.compareTo(b.$2.startTime),
                    );
                  }

                  if (daysEntries.isEmpty) {
                    return const Center(
                      child: Text(
                        'No courses this week',
                        style: TextStyle(color: kLTextSecondary),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: daysEntries.length,
                    itemBuilder: (context, index) {
                      final entry = daysEntries[index];
                      return _buildDayCard(entry.key, entry.value);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String weekTitle) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: kHeaderGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Time Table',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _previousWeek,
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  Text(
                    weekTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    onPressed: _nextWeek,
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayCard(DateTime day, List<(Course, Session)> courses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            DateFormat('EEEE, MMM d').format(day),
            style: const TextStyle(
              color: kPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ),
        ...courses.map((e) => _buildCourseItem(e.$1, e.$2)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCourseItem(Course course, Session session) {
    final startTimeStr = DateFormat('h:mm a').format(session.startTime);
    final endTimeStr = DateFormat('h:mm a').format(session.endTime);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: kPrimary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  startTimeStr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kPrimary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  endTimeStr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kPrimary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: kLTextPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: kLTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        session.status == SessionStatus.offline
                            ? 'On Campus'
                            : session.status.name,
                        style: const TextStyle(
                          color: kLTextSecondary,
                          fontSize: 13,
                        ),
                      ),
                      if (session.section.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: kPrimary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Sec ${session.section}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: kPrimary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kLTextSecondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.meeting_room_rounded,
                              size: 10,
                              color: kLTextSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              session.room == "Ipresent-R1" ? "R1" : "R2",
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: kLTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
