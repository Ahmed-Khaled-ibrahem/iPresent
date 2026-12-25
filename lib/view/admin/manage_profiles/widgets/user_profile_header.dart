import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/profile.dart';

class UserProfileHeader extends StatelessWidget {
  final Profile profile;
  final Color color;
  final String initials;

  const UserProfileHeader({
    super.key,
    required this.profile,
    required this.color,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kPrimary, kPrimaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background pattern or decoration can go here
          Positioned(
            right: -50,
            top: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Avatar
                Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: profile.profilePictureUrl != null
                      ? ClipOval(
                          child: Image.network(
                            profile.profilePictureUrl!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              color: kPrimary,
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                // Name
                Text(
                  '${profile.firstName ?? ''} ${profile.lastName ?? ''}'
                          .trim()
                          .isEmpty
                      ? profile.email
                      : '${profile.firstName ?? ''} ${profile.lastName ?? ''}'
                            .trim(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                // Role badge
                LBadge(
                  label: profile.role.name.toUpperCase(),
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
