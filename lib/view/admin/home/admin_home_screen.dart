import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../welcome_screen/welcome_screen.dart';
import '../manage_courses/rtdb_editor_screen.dart';
import '../../../providers/rtdb_providers.dart';
import '../manage_profiles/users_management_screen.dart';
import '../../../providers/users_provider.dart';
import '../../../core/theme/light_theme.dart';
import 'widgets/home_widgets.dart';

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _headerCtrl;
  late final AnimationController _cardsCtrl;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cardsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _headerFade = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));

    _headerCtrl.forward().then((_) => _cardsCtrl.forward());
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _cardsCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const LogoutDialog(),
    );
    if (confirmed != true) return;

    setState(() => _loggingOut = true);
    HapticFeedback.lightImpact();
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => const WelcomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
        (route) => false,
      );
    }
  }

  void _navigate(Widget screen) {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => screen,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: anim, child: child),
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'Admin';
    final name = email.split('@').first;

    final usersAsync = ref.watch(allUsersStreamProvider);
    final coursesAsync = ref.watch(coursesStreamProvider);
    final unisAsync = ref.watch(universitiesStreamProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kLBg,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SlideTransition(
                position: _headerSlide,
                child: FadeTransition(
                  opacity: _headerFade,
                  child: AdminHeroHeader(
                    name: name,
                    onLogout: _loggingOut ? null : _logout,
                    loggingOut: _loggingOut,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              sliver: SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _headerFade,
                  child: AdminQuickStats(
                    userCount: usersAsync.value?.length ?? 0,
                    courseCount: coursesAsync.value?.length ?? 0,
                    uniCount: unisAsync.value?.length ?? 0,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              sliver: SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _cardsCtrl,
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 18,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [kPrimary, kPrimaryLight],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Admin Tools',
                        style: TextStyle(
                          color: kLTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  AdminFeatureCard(
                    animCtrl: _cardsCtrl,
                    delay: 0,
                    icon: Icons.manage_accounts_rounded,
                    iconGradient: const [kPrimary, kPrimaryLight],
                    title: 'Manage Profiles',
                    subtitle:
                        'View, search, edit and delete user accounts. Add new students, instructors and admins.',
                    tags: const ['Users', 'Roles', 'Search'],
                    tagColor: kPrimary,
                    onTap: () => _navigate(const UsersManagementScreen()),
                  ),
                  const SizedBox(height: 14),
                  AdminFeatureCard(
                    animCtrl: _cardsCtrl,
                    delay: 120,
                    icon: Icons.storage_rounded,
                    iconGradient: const [Color(0xff7C3AED), Color(0xffA78BFA)],
                    title: 'Manage Database',
                    subtitle:
                        'Edit universities, programmes, levels and courses. Manage timetables in the realtime database.',
                    tags: const ['Courses', 'RTDB', 'Timetable'],
                    tagColor: const Color(0xff7C3AED),
                    onTap: () => _navigate(const RtdbEditorScreen()),
                  ),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
