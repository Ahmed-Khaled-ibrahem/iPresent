import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

enum BadgeStatus {
  present,
  absent,
  late,
  approved,
  underReview,
  missing,
  safe,
  warn1,
  warn2,
  deprived,
  connected,
  active,
  notActive,
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BadgeStatus status;

  @override
  Widget build(BuildContext context) {
    final config = _config();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.bg,
        border: Border.all(color: config.border, width: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (config.icon != null) ...[
            Icon(config.icon, size: 12, color: config.text),
            const SizedBox(width: 4),
          ],
          Text(
            config.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: config.text,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeConfig _config() {
    switch (status) {
      case BadgeStatus.present:
        return _BadgeConfig(
          'Present',
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.greenText,
          null,
        );
      case BadgeStatus.absent:
        return _BadgeConfig(
          'Absent',
          AppColors.redLight,
          AppColors.redBorder,
          AppColors.redText,
          null,
        );
      case BadgeStatus.late:
        return _BadgeConfig(
          'Late',
          AppColors.orangeLight,
          AppColors.orangeBorder,
          AppColors.orangeText,
          null,
        );
      case BadgeStatus.approved:
        return _BadgeConfig(
          'Approved',
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.greenText,
          Icons.check_circle_outline_rounded,
        );
      case BadgeStatus.underReview:
        return _BadgeConfig(
          'Under Review',
          AppColors.background,
          AppColors.grey,
          AppColors.textSecondary,
          Icons.access_time_rounded,
        );
      case BadgeStatus.missing:
        return _BadgeConfig(
          'Missing Excuse',
          AppColors.amberLight,
          AppColors.amberBorder,
          AppColors.amber,
          Icons.info_outline_rounded,
        );
      case BadgeStatus.safe:
        return _BadgeConfig(
          'Safe',
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.greenText,
          null,
        );
      case BadgeStatus.warn1:
        return _BadgeConfig(
          '1st Warning',
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.greenText,
          null,
        );
      case BadgeStatus.warn2:
        return _BadgeConfig(
          '2nd Warning',
          AppColors.orangeLight,
          AppColors.orangeBorder,
          AppColors.orangeText,
          null,
        );
      case BadgeStatus.deprived:
        return _BadgeConfig(
          'Deprivation',
          AppColors.redLight,
          AppColors.redBorder,
          AppColors.redText,
          null,
        );
      case BadgeStatus.connected:
        return _BadgeConfig(
          'Connected',
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.greenText,
          null,
        );
      case BadgeStatus.active:
        return _BadgeConfig(
          'Active',
          AppColors.primaryLight,
          const Color(0xFFB8BFF0),
          AppColors.primary,
          null,
        );
      case BadgeStatus.notActive:
        return _BadgeConfig(
          'Not Active',
          AppColors.greyLight,
          AppColors.grey,
          AppColors.grey,
          null,
        );
    }
  }
}

class _BadgeConfig {
  final String label;
  final Color bg, border, text;
  final IconData? icon;

  const _BadgeConfig(this.label, this.bg, this.border, this.text, this.icon);
}

// ─── App Header ──────────────────────────────────────────────────────────────

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.title, this.bottom, this.leading});

  final String title;
  final PreferredSizeWidget? bottom;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      centerTitle: true,
      elevation: 0,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
      ),
      leading: leading,
      bottom: bottom,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }
}

// ─── App Card ────────────────────────────────────────────────────────────────

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      ),
    );
  }
}

// ─── Session Date Row ─────────────────────────────────────────────────────────

class SessionRow extends StatelessWidget {
  const SessionRow({
    super.key,
    required this.date,
    required this.time,
    required this.status,
    this.hasExcuse = false,
  });

  final String date;
  final String time;
  final BadgeStatus status;
  final bool hasExcuse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 16,
            color: AppColors.grey,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          if (hasExcuse) ...[
            Icon(
              Icons.file_present_outlined,
              size: 16,
              color: AppColors.primary.withOpacity(0.6),
            ),
            const SizedBox(width: 6),
          ],
          StatusBadge(status: status),
        ],
      ),
    );
  }
}

// ─── BLE Status Card ─────────────────────────────────────────────────────────

class BleStatusCard extends StatelessWidget {
  const BleStatusCard({
    super.key,
    required this.isConnected,
    this.location = '',
  });

  final bool isConnected;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bluetooth, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BLE Status',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  isConnected
                      ? 'Auto-Attendance Active${location.isNotEmpty ? ' · $location' : ''}'
                      : 'Not connected',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
              ],
            ),
          ),
          if (isConnected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Connected',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.greenText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Absence Progress Card (used in course detail header) ────────────────────

class AbsenceProgressHeader extends StatelessWidget {
  const AbsenceProgressHeader({
    super.key,
    required this.courseCode,
    required this.absenceHours,
    required this.maxHours,
  });

  final String courseCode;
  final int absenceHours;
  final int maxHours;

  BadgeStatus get _statusBadge {
    if (absenceHours >= maxHours) return BadgeStatus.deprived;
    if (absenceHours >= (maxHours * 0.8).round()) return BadgeStatus.warn2;
    if (absenceHours >= (maxHours * 0.4).round()) return BadgeStatus.warn1;
    return BadgeStatus.safe;
  }

  Color get _progressColor {
    final ratio = absenceHours / maxHours;
    if (ratio >= 0.9) return AppColors.red;
    if (ratio >= 0.7) return AppColors.orange;
    if (ratio >= 0.4) return AppColors.green;
    return AppColors.green;
  }

  @override
  Widget build(BuildContext context) {
    final progress = (absenceHours / maxHours).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${absenceHours}h out of ${maxHours}h',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              StatusBadge(status: _statusBadge),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Absence',
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WarnChip(
                  hours: (maxHours * 0.4).round(),
                  label: '1st Warning',
                  color: AppColors.green,
                  bg: AppColors.greenLight,
                  border: AppColors.greenBorder,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WarnChip(
                  hours: (maxHours * 0.8).round(),
                  label: '2nd Warning',
                  color: AppColors.orangeText,
                  bg: AppColors.orangeLight,
                  border: AppColors.orangeBorder,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WarnChip(
                  hours: maxHours,
                  label: 'Deprivation',
                  color: AppColors.redText,
                  bg: AppColors.redLight,
                  border: AppColors.redBorder,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WarnChip extends StatelessWidget {
  const _WarnChip({
    required this.hours,
    required this.label,
    required this.color,
    required this.bg,
    required this.border,
  });

  final int hours;
  final String label;
  final Color color, bg, border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${hours}h',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}

// ─── Info Row (for profile) ───────────────────────────────────────────────────

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textHint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 2),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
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
