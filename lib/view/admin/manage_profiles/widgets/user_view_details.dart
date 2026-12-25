import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/profile.dart';

class UserViewDetails extends StatelessWidget {
  final Profile profile;
  final VoidCallback onDelete;
  final bool deleting;

  const UserViewDetails({
    super.key,
    required this.profile,
    required this.onDelete,
    required this.deleting,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM dd, yyyy · HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LSectionHeader('Account Information'),
        const SizedBox(height: 8),
        _InfoCard(
          children: [
            _InfoRow(
              icon: Icons.email_rounded,
              label: 'Email',
              value: profile.email,
            ),
            _InfoRow(
              icon: Icons.badge_rounded,
              label: 'User ID',
              value: profile.id,
              copyable: true,
            ),
            if (profile.universityId != null)
              _InfoRow(
                icon: Icons.school_rounded,
                label: 'University ID',
                value: profile.universityId!,
              ),
            if (profile.levelCode != null)
              _InfoRow(
                icon: Icons.layers_rounded,
                label: 'Level',
                value: profile.levelCode!,
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (profile.phoneId != null || profile.phoneModel != null) ...[
          const LSectionHeader('Device Information'),
          const SizedBox(height: 8),
          _InfoCard(
            children: [
              if (profile.phoneModel != null)
                _InfoRow(
                  icon: Icons.phone_android_rounded,
                  label: 'Phone Model',
                  value: profile.phoneModel!,
                ),
              if (profile.phoneId != null)
                _InfoRow(
                  icon: Icons.fingerprint_rounded,
                  label: 'Phone ID',
                  value: profile.phoneId!,
                  copyable: true,
                ),
              if (profile.lastTimeReLinked != null)
                _InfoRow(
                  icon: Icons.link_rounded,
                  label: 'Last Re-linked',
                  value: fmt.format(profile.lastTimeReLinked!),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        const LSectionHeader('Timestamps'),
        const SizedBox(height: 8),
        _InfoCard(
          children: [
            _InfoRow(
              icon: Icons.calendar_today_rounded,
              label: 'Created',
              value: fmt.format(profile.createdAt),
            ),
            _InfoRow(
              icon: Icons.update_rounded,
              label: 'Updated',
              value: fmt.format(profile.updatedAt),
            ),
          ],
        ),
        const SizedBox(height: 40),
        LGradientButton(
          label: deleting ? 'Deleting...' : 'Delete Account',
          icon: Icons.delete_forever_rounded,
          onTap: deleting ? null : onDelete,
          loading: deleting,
          overrideColor: kDanger,
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'This action cannot be undone',
            style: TextStyle(
              color: kDanger,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: kLCard(radius: 20),
      padding: const EdgeInsets.all(4),
      child: Column(
        children: children.asMap().entries.map((e) {
          return Column(
            children: [
              e.value,
              if (e.key < children.length - 1)
                Divider(
                  height: 1,
                  color: kLBorder.withValues(alpha: 0.5),
                  indent: 52,
                  endIndent: 16,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool copyable;

  const _InfoRow({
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
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: kLTextSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: kLTextPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (copyable)
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                showLSnack(context, 'Copied to clipboard!');
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: kPrimaryGlow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.copy_rounded,
                  color: kPrimary,
                  size: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
