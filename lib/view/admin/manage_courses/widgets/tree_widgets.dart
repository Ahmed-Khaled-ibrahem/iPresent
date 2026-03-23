import 'package:flutter/material.dart';
import '../../../../core/theme/light_theme.dart';

class CourseTreeRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final bool expanded;
  final Animation<double> iconTurn;
  final VoidCallback onToggle;
  final double indent;
  final List<Widget> actions;

  const CourseTreeRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.expanded,
    required this.iconTurn,
    required this.onToggle,
    this.indent = 0,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14 + indent, 12, 12, 12),
      child: Row(
        children: [
          lIconBox(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: kLTextSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      LBadge(label: badge, color: badgeColor),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ...actions,
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: kLSurface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: RotationTransition(
                turns: iconTurn,
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: kLTextSecondary,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CourseIconAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? tooltip;

  const CourseIconAction({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip ?? '',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
        ),
      ),
    );
  }
}

class CourseEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const CourseEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: kPrimaryGlow,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: kPrimary, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: kLTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: kLTextSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
