import 'package:flutter/material.dart';
import 'package:ipresent/core/theme/light_theme.dart';
import 'package:ipresent/view/student/widgets/student_widgets.dart';

class ExcusesHeader extends StatelessWidget {
  final TabController tabController;

  const ExcusesHeader({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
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
            color: kPrimary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Attendance Excuses',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _PillTabBar(controller: tabController),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillTabBar extends StatefulWidget {
  final TabController controller;

  const _PillTabBar({required this.controller});

  @override
  State<_PillTabBar> createState() => _PillTabBarState();
}

class _PillTabBarState extends State<_PillTabBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _PillTab(
            label: 'Absent',
            isActive: widget.controller.index == 0,
            onTap: () => widget.controller.animateTo(0),
          ),
          _PillTab(
            label: 'Submitted',
            isActive: widget.controller.index == 1,
            onTap: () => widget.controller.animateTo(1),
          ),
        ],
      ),
    );
  }
}

class _PillTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _PillTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isActive ? kPrimary : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class StudentExcuseCard extends StatelessWidget {
  final String courseCode;
  final String courseName;
  final String date;
  final String time;
  final String? section;
  final StudentBadgeStatus status;
  final String? instructorComment;
  final VoidCallback onAction;
  final String actionLabel;

  const StudentExcuseCard({
    super.key,
    required this.courseCode,
    required this.courseName,
    required this.date,
    required this.time,
    this.section,
    required this.status,
    this.instructorComment,
    required this.onAction,
    required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: kLCard(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courseCode,
                      style: const TextStyle(
                        color: kLTextPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      courseName,
                      style: const TextStyle(
                        color: kLTextSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StudentStatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.access_time_filled_rounded,
                size: 14,
                color: kLTextSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${date.isNotEmpty ? '$date · ' : ''}$time${section != null && section!.isNotEmpty ? ' \n Section : $section' : ''}',
                  style: const TextStyle(
                    color: kLTextSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if(section != null && section!.isNotEmpty)
          Row(
            children: [
              Icon(Icons.place, size: 16, color: kLTextSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  section.toString(),
                  style: const TextStyle(
                    color: kLTextSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (instructorComment != null) ...[
            const SizedBox(height: 16),
            const Text(
              'INSTRUCTOR COMMENT',
              style: TextStyle(
                color: kLTextSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kLBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kLBorder.withOpacity(0.5)),
              ),
              child: Text(
                instructorComment!,
                style: const TextStyle(
                  color: kLTextPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          LGradientButton(
            label: actionLabel,
            onTap: onAction,
            height: 44,
            overrideColor: status == StudentBadgeStatus.missing
                ? null
                : kLTextHint,
          ),
        ],
      ),
    );
  }
}
