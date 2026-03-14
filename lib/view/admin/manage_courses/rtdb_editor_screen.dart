import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/view/admin/manage_courses/rtdb_providers.dart';
import 'courses_screen.dart';
import '../../../core/theme/light_theme.dart';
import 'universities_screen.dart';

class RtdbEditorScreen extends ConsumerWidget {
  const RtdbEditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesStreamProvider);
    final unisAsync = ref.watch(universitiesStreamProvider);

    final courseCount = coursesAsync.value?.length ?? 0;
    final uniCount = unisAsync.value?.length ?? 0;
    final programmeCount = unisAsync.value
            ?.fold<int>(0, (sum, u) => sum + u.programmes.length) ??
        0;
    final levelCount = unisAsync.value?.fold<int>(
            0,
            (sum, u) =>
                sum +
                u.programmes.fold<int>(
                    0, (s, p) => s + p.levels.length)) ??
        0;

    return Theme(
      data: lightEditorTheme,
      child: Scaffold(
        backgroundColor: kLBg,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── App Bar ──────────────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: kLSurface,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: _HeaderBanner(
                  courseCount: courseCount,
                  uniCount: uniCount,
                  programmeCount: programmeCount,
                  levelCount: levelCount,
                ),
              ),
              title: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: kPrimaryContainer(radius: 9),
                    child: const Icon(Icons.storage_rounded,
                        color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Database Editor',
                    style: TextStyle(
                        color: kLTextPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 18),
                  ),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const LSectionHeader('Quick Access'),
                  const SizedBox(height: 10),

                  // Navigation cards
                  Row(
                    children: [
                      Expanded(
                        child: _NavCard(
                          icon: Icons.menu_book_rounded,
                          label: 'Courses',
                          subtitle: '$courseCount total',
                          color: kPrimary,
                          onTap: () => _push(context, const CoursesScreen()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _NavCard(
                          icon: Icons.account_balance_rounded,
                          label: 'Universities',
                          subtitle: '$uniCount total',
                          color: const Color(0xff7C3AED),
                          onTap: () =>
                              _push(context, const UniversitiesScreen()),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const LSectionHeader('Realtime Overview'),
                  const SizedBox(height: 10),

                  // Recent courses
                  _LiveCoursesSection(),
                  const SizedBox(height: 20),

                  // University tree preview
                  _LiveUniversitiesSection(),
                  const SizedBox(height: 30),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => Theme(
          data: lightEditorTheme,
          child: screen,
        ),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }
}

// ─── Header Banner ────────────────────────────────────────────────────────────
class _HeaderBanner extends StatelessWidget {
  final int courseCount;
  final int uniCount;
  final int programmeCount;
  final int levelCount;

  const _HeaderBanner({
    required this.courseCount,
    required this.uniCount,
    required this.programmeCount,
    required this.levelCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: kHeaderGradient,
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: 10,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          // Content
          Padding(
            padding:
                const EdgeInsets.fromLTRB(20, 70, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Firebase RTDB',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'iPresent Database',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _StatPill(label: '$courseCount Courses'),
                      const SizedBox(width: 8),
                      _StatPill(label: '$uniCount Unis'),
                      const SizedBox(width: 8),
                      _StatPill(label: '$programmeCount Progs'),
                      const SizedBox(width: 8),
                      _StatPill(label: '$levelCount Levels'),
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

class _StatPill extends StatelessWidget {
  final String label;
  const _StatPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3)),
    );
  }
}

// ─── Nav Card ─────────────────────────────────────────────────────────────────
class _NavCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  State<_NavCard> createState() => _NavCardState();
}

class _NavCardState extends State<_NavCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.identity()..scale(_pressed ? 0.96 : 1.0),
        transformAlignment: Alignment.center,
        decoration: kLCard(elevated: true),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  widget.color,
                  widget.color.withOpacity(0.7),
                ]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Icon(widget.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 14),
            Text(widget.label,
                style: const TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
            const SizedBox(height: 4),
            Text(widget.subtitle,
                style: const TextStyle(
                    color: kLTextSecondary, fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Manage',
                          style: TextStyle(
                              color: widget.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded,
                          color: widget.color, size: 13),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Live Courses Section ─────────────────────────────────────────────────────
class _LiveCoursesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(coursesStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            lIconBox(Icons.menu_book_rounded, kPrimary),
            const SizedBox(width: 10),
            const Text('Courses',
                style: TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
            const SizedBox(width: 8),
            _LiveDot(),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => Theme(
                        data: lightEditorTheme,
                        child: const CoursesScreen())),
              ),
              child: const Text('See all',
                  style: TextStyle(
                      color: kPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        async.when(
          data: (courses) {
            if (courses.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: kLCard(),
                child: const Text('No courses yet.',
                    style: TextStyle(
                        color: kLTextSecondary, fontSize: 13)),
              );
            }
            final preview = courses.take(3).toList();
            return Column(
              children: preview
                  .map((c) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: kLCard(radius: 12),
                        child: ListTile(
                          leading: lIconBox(
                              Icons.menu_book_rounded, kPrimary),
                          title: Text(c.name,
                              style: const TextStyle(
                                  color: kLTextPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          subtitle: Text(c.id,
                              style: const TextStyle(
                                  color: kLTextSecondary,
                                  fontSize: 11)),
                          trailing: LBadge(
                              label: '${c.classes.length} cls',
                              color: kPrimary),
                        ),
                      ))
                  .toList(),
            );
          },
          loading: () => _Skeleton(),
          error: (e, _) => Text('Error: $e',
              style: const TextStyle(color: kDanger)),
        ),
      ],
    );
  }
}

// ─── Live Universities Section ────────────────────────────────────────────────
class _LiveUniversitiesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(universitiesStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            lIconBox(Icons.account_balance_rounded,
                const Color(0xff7C3AED)),
            const SizedBox(width: 10),
            const Text('Universities',
                style: TextStyle(
                    color: kLTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
            const SizedBox(width: 8),
            _LiveDot(),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => Theme(
                        data: lightEditorTheme,
                        child: const UniversitiesScreen())),
              ),
              child: const Text('See all',
                  style: TextStyle(
                      color: kPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        async.when(
          data: (unis) {
            if (unis.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: kLCard(),
                child: const Text('No universities yet.',
                    style: TextStyle(
                        color: kLTextSecondary, fontSize: 13)),
              );
            }
            return Column(
              children: unis
                  .map((u) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: kLCard(radius: 12),
                        child: ListTile(
                          leading: lIconBox(
                              Icons.account_balance_rounded,
                              const Color(0xff7C3AED)),
                          title: Text(u.name,
                              style: const TextStyle(
                                  color: kLTextPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          subtitle: Text(u.code,
                              style: const TextStyle(
                                  color: kLTextSecondary,
                                  fontSize: 11)),
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              LBadge(
                                  label:
                                      '${u.programmes.length} progs',
                                  color: const Color(0xff7C3AED)),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            );
          },
          loading: () => _Skeleton(),
          error: (e, _) => Text('Error: $e',
              style: const TextStyle(color: kDanger)),
        ),
      ],
    );
  }
}

// ─── Live indicator dot ───────────────────────────────────────────────────────
class _LiveDot extends StatefulWidget {
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: kSuccessBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kSuccess.withOpacity(_pulse.value),
              ),
            ),
            const SizedBox(width: 4),
            Text('Live',
                style: TextStyle(
                    color: kSuccess.withOpacity(_pulse.value),
                    fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton loader ─────────────────────────────────────────────────────────
class _Skeleton extends StatefulWidget {
  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 0.9).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Column(
        children: List.generate(
          2,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            height: 68,
            decoration: BoxDecoration(
              color: kLBorder.withOpacity(_anim.value),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
