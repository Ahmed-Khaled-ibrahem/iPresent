import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/light_theme.dart';

enum StudentBadgeStatus {
  present,
  partial,
  absent,
  late,
  approved,
  underReview,
  missing,
  safe,
  warn1,
  warn2,
  deprived,
  active,
  notActive,
  declined,
}

class StudentStatusBadge extends StatelessWidget {
  final StudentBadgeStatus status;

  const StudentStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (config.icon != null) ...[
            Icon(config.icon, size: 12, color: Colors.white),
            const SizedBox(width: 5),
          ],
          Text(
            config.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeConfig _getConfig() {
    switch (status) {
      case StudentBadgeStatus.present:
        return const _BadgeConfig('PRESENT', kSuccess, null);
      case StudentBadgeStatus.partial:
        return const _BadgeConfig('PARTIAL', Colors.blue, null);
      case StudentBadgeStatus.absent:
        return const _BadgeConfig('ABSENT', kDanger, null);
      case StudentBadgeStatus.late:
        return const _BadgeConfig('LATE', kWarning, null);
      case StudentBadgeStatus.approved:
        return const _BadgeConfig(
          'APPROVED',
          kSuccess,
          Icons.check_circle_rounded,
        );
      case StudentBadgeStatus.underReview:
        return const _BadgeConfig(
          'UNDER REVIEW',
          kLTextSecondary,
          Icons.access_time_filled_rounded,
        );
      case StudentBadgeStatus.missing:
        return const _BadgeConfig('MISSING', kWarning, Icons.info_rounded);
      case StudentBadgeStatus.safe:
        return const _BadgeConfig('SAFE', kSuccess, null);
      case StudentBadgeStatus.warn1:
        return const _BadgeConfig('1st WARNING', kWarning, null);
      case StudentBadgeStatus.warn2:
        return const _BadgeConfig('2nd WARNING', Colors.orange, null);
      case StudentBadgeStatus.deprived:
        return const _BadgeConfig('DEPRIVED', kDanger, null);
      case StudentBadgeStatus.active:
        return const _BadgeConfig('ACTIVE', kSuccess, Icons.wifi_rounded);
      case StudentBadgeStatus.notActive:
        return const _BadgeConfig(
          'INACTIVE',
          kLTextSecondary,
          Icons.wifi_off_rounded,
        );
      case StudentBadgeStatus.declined:
        return const _BadgeConfig(
          'DECLINED',
          kDanger,
          Icons.cancel_rounded,
        );
    }
  }
}

class _BadgeConfig {
  final String label;
  final Color color;
  final IconData? icon;

  const _BadgeConfig(this.label, this.color, this.icon);
}

class StudentInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool copyable;

  const StudentInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          lIconBox(icon, kPrimary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: kLTextSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: kLTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (copyable)
            const Icon(Icons.copy_rounded, color: kLTextHint, size: 16),
        ],
      ),
    );
  }
}
