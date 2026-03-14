import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../providers/profile.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../widgets/shared_widgets.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<StudentHomeScreen> {
  int _selectedDay = 0;

  final _days = [
    '01\nSun',
    '02\nMon',
    '03\nTue',
    '04\nWed',
    '05\nThu',
    '06\nFri',
  ];
  final _dayLabels = ['01', '02', '03', '04', '05', '06'];
  final _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today\'s class',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DateStrip(
                    selectedIndex: _selectedDay,
                    onDaySelected: (i) => setState(() => _selectedDay = i),
                    dayNums: _dayLabels,
                    dayNames: _dayNames,
                  ),
                  const SizedBox(height: 12),
                  ..._buildClassCards(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final profile = ref.watch(profileProvider);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile!.firstName ?? '',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        profile.phoneModel ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.75),
                        ),
                      ),
                    ],
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        ),
                        icon: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '6',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const BleStatusCard(
                isConnected: true,
                location: '0.601 classroom',
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildClassCards() {
    return [];
    // return DummyData.todayClasses
    //     .map(
    //       (cls) => Padding(
    //         padding: const EdgeInsets.only(bottom: 12),
    //         child: AppCard(
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               Row(
    //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                 children: [
    //                   _ClassBadge(
    //                     isCanceled: cls.isCanceled,
    //                     isOnline: cls.isOnline,
    //                   ),
    //                   if (!cls.isCanceled)
    //                     Icon(
    //                       Icons.wifi_tethering_rounded,
    //                       size: 16,
    //                       color: AppColors.primary.withOpacity(0.6),
    //                     ),
    //                 ],
    //               ),
    //               const SizedBox(height: 8),
    //               Row(
    //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                 crossAxisAlignment: CrossAxisAlignment.end,
    //                 children: [
    //                   Column(
    //                     crossAxisAlignment: CrossAxisAlignment.start,
    //                     children: [
    //                       Text(
    //                         cls.courseCode,
    //                         style: const TextStyle(
    //                           fontSize: 22,
    //                           fontWeight: FontWeight.w700,
    //                           color: AppColors.textPrimary,
    //                         ),
    //                       ),
    //                       const SizedBox(height: 4),
    //                       Text(
    //                         '${cls.timeRange}\n${cls.section}\n${cls.room}',
    //                         style: const TextStyle(
    //                           fontSize: 13,
    //                           color: AppColors.textHint,
    //                           height: 1.6,
    //                         ),
    //                       ),
    //                     ],
    //                   ),
    //                   _ActionButton(
    //                     label: cls.isCanceled
    //                         ? 'View Details'
    //                         : 'Check Attendance',
    //                     onTap: () {},
    //                   ),
    //                 ],
    //               ),
    //             ],
    //           ),
    //         ),
    //       ),
    //     )
    //     .toList();
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.selectedIndex,
    required this.onDaySelected,
    required this.dayNums,
    required this.dayNames,
  });

  final int selectedIndex;
  final ValueChanged<int> onDaySelected;
  final List<String> dayNums;
  final List<String> dayNames;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textHint,
              ),
              const SizedBox(width: 6),
              const Text(
                'Nov',
                style: TextStyle(fontSize: 13, color: AppColors.textHint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(dayNums.length, (i) {
                final isActive = i == selectedIndex;
                return GestureDetector(
                  onTap: () => onDaySelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    width: 44,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          dayNums[i],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dayNames[i],
                          style: TextStyle(
                            fontSize: 10,
                            color: isActive ? Colors.white : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassBadge extends StatelessWidget {
  const _ClassBadge({required this.isCanceled, required this.isOnline});

  final bool isCanceled, isOnline;

  @override
  Widget build(BuildContext context) {
    if (isCanceled) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.redLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Canceled',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.redText,
          ),
        ),
      );
    }
    if (isOnline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Online',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'On Campus',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
