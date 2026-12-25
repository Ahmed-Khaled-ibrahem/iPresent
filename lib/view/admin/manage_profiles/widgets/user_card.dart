import 'package:material_ui/material_ui.dart';
import '../../../../models/profile.dart';
import '../../../../core/theme/app_theme.dart';

class UserCard extends StatefulWidget {
  final Profile profile;
  final VoidCallback onTap;
  final int index;

  const UserCard({
    super.key,
    required this.profile,
    required this.onTap,
    this.index = 0,
  });

  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _fade;
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.index * 60), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.profile;
    final color = roleColor(u.role.name);
    final initials = _initials(u);

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          child: GestureDetector(
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _hovering = true),
            onTapUp: (_) => setState(() => _hovering = false),
            onTapCancel: () => setState(() => _hovering = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(bottom: 10),
              transform: Matrix4.diagonal3Values(
                _hovering ? 0.98 : 1.0,
                _hovering ? 0.98 : 1.0,
                1.0,
              ),
              transformAlignment: Alignment.center,
              decoration: BoxDecoration(
                
                gradient: const LinearGradient(
                  colors: [Color(0xFFF5F5F5), Color(0xFFFAFAFA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _hovering
                      ? kPrimary.withValues(alpha: 0.5)
                      : Color(0xFFE0E0E0),
                  width: _hovering ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _hovering
                        ? kPrimary.withValues(alpha: 0.15)
                        : Colors.black.withValues(alpha: 0.08),
                    blurRadius: _hovering ? 20 : 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              color.withValues(alpha: 0.2),
                              color.withValues(alpha: 0.05),
                            ],
                          ),
                          border: Border.all(
                              color: color.withValues(alpha: 0.4), width: 2),
                        ),
                        child: u.profilePictureUrl != null
                            ? ClipOval(
                                child: Image.network(
                                  u.profilePictureUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _initialsWidget(initials, color),
                                ),
                              )
                            : _initialsWidget(initials, color),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(roleIcon(u.role.name),
                              size: 8, color: Colors.white),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${u.firstName ?? ''} ${u.lastName ?? ''}'.trim().isEmpty
                              ? 'No name'
                              : '${u.firstName ?? ''} ${u.lastName ?? ''}'.trim(),
                          style: const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          u.email,
                          style: const TextStyle(
                            color: Color(0xFF666666),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (u.universityId != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            'ID: ${u.universityId}',
                            style: TextStyle(
                              color: kPrimaryLight.withValues(alpha: 0.7),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Role badge + arrow
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _RoleBadge(role: u.role.name),
                      const SizedBox(height: 8),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Color(0xFF666666),
                        size: 14,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _initialsWidget(String initials, Color color) {
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );
  }

  String _initials(Profile p) {
    final f = p.firstName?.isNotEmpty == true ? p.firstName![0] : '';
    final l = p.lastName?.isNotEmpty == true ? p.lastName![0] : '';
    return (f + l).toUpperCase().isEmpty ? '?' : (f + l).toUpperCase();
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final color = roleColor(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
