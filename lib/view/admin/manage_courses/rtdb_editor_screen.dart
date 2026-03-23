import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/light_theme.dart';
import '../../../core/widgets/widgets.dart';
import 'courses_screen.dart';
import '../../../providers/rtdb_providers.dart';
import 'universities_screen.dart';
import 'widgets/editor_widgets.dart';

class RtdbEditorScreen extends ConsumerWidget {
  const RtdbEditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesStreamProvider);
    final unisAsync = ref.watch(universitiesStreamProvider);

    final courseCount = coursesAsync.value?.length ?? 0;
    final uniCount = unisAsync.value?.length ?? 0;
    final programmeCount =
        unisAsync.value?.fold<int>(0, (sum, u) => sum + u.programmes.length) ??
        0;
    final levelCount =
        unisAsync.value?.fold<int>(
          0,
          (sum, u) =>
              sum + u.programmes.fold<int>(0, (s, p) => s + p.levels.length),
        ) ??
        0;

    return Theme(
      data: lightEditorTheme,
      child: Scaffold(
        backgroundColor: kLBg,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: kLSurface,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: RtdbHeaderBanner(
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
                    child: const Icon(
                      Icons.storage_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Database Editor',
                    style: TextStyle(
                      color: kLTextPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const LSectionHeader('Quick Access'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: RtdbNavCard(
                          icon: Icons.menu_book_rounded,
                          label: 'Courses',
                          subtitle: '$courseCount total',
                          color: kPrimary,
                          onTap: () => _push(context, const CoursesScreen()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RtdbNavCard(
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
                  _LiveCoursesSection(),
                  const SizedBox(height: 20),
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
        pageBuilder: (_, anim, __) =>
            Theme(data: lightEditorTheme, child: screen),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }
}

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
            const Text(
              'Courses',
              style: TextStyle(
                color: kLTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            const LiveDot(),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Theme(
                    data: lightEditorTheme,
                    child: const CoursesScreen(),
                  ),
                ),
              ),
              child: const Text(
                'See all',
                style: TextStyle(
                  color: kPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
                child: const Text(
                  'No courses yet.',
                  style: TextStyle(color: kLTextSecondary, fontSize: 13),
                ),
              );
            }
            final preview = courses.take(3).toList();
            return Column(
              children: preview
                  .map(
                    (c) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: kLCard(radius: 12),
                      child: ListTile(
                        leading: lIconBox(Icons.menu_book_rounded, kPrimary),
                        title: Text(
                          c.name,
                          style: const TextStyle(
                            color: kLTextPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          c.id,
                          style: const TextStyle(
                            color: kLTextSecondary,
                            fontSize: 11,
                          ),
                        ),
                        trailing: LBadge(
                          label: '${c.classes.length} cls',
                          color: kPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () =>
              const ShimmerSkeleton(height: 68, itemCount: 2, borderRadius: 12),
          error: (e, _) =>
              Text('Error: $e', style: const TextStyle(color: kDanger)),
        ),
      ],
    );
  }
}

class _LiveUniversitiesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(universitiesStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            lIconBox(Icons.account_balance_rounded, const Color(0xff7C3AED)),
            const SizedBox(width: 10),
            const Text(
              'Universities',
              style: TextStyle(
                color: kLTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            const LiveDot(),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Theme(
                    data: lightEditorTheme,
                    child: const UniversitiesScreen(),
                  ),
                ),
              ),
              child: const Text(
                'See all',
                style: TextStyle(
                  color: kPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
                child: const Text(
                  'No universities yet.',
                  style: TextStyle(color: kLTextSecondary, fontSize: 13),
                ),
              );
            }
            return Column(
              children: unis
                  .map(
                    (u) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: kLCard(radius: 12),
                      child: ListTile(
                        leading: lIconBox(
                          Icons.account_balance_rounded,
                          const Color(0xff7C3AED),
                        ),
                        title: Text(
                          u.name,
                          style: const TextStyle(
                            color: kLTextPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          u.code,
                          style: const TextStyle(
                            color: kLTextSecondary,
                            fontSize: 11,
                          ),
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            LBadge(
                              label: '${u.programmes.length} progs',
                              color: const Color(0xff7C3AED),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () =>
              const ShimmerSkeleton(height: 68, itemCount: 2, borderRadius: 12),
          error: (e, _) =>
              Text('Error: $e', style: const TextStyle(color: kDanger)),
        ),
      ],
    );
  }
}
