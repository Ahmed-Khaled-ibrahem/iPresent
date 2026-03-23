import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/light_theme.dart';
import '../../../models/university_model.dart';
import '../../../providers/rtdb_providers.dart';
import 'widgets/course_dialogs.dart';
import 'widgets/tree_widgets.dart';
import 'widgets/university_tiles.dart';

class UniversitiesScreen extends ConsumerWidget {
  const UniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unisAsync = ref.watch(universitiesStreamProvider);

    return Scaffold(
      backgroundColor: kLBg,
      appBar: AppBar(
        backgroundColor: kLBg,
        elevation: 0,
        title: const Text('Universities'),
        leading: BackButton(color: kLTextPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: LGradientButton(
              label: 'Add University',
              icon: Icons.add_rounded,
              height: 40,
              onTap: () => _showUniDialog(context, ref, null),
            ),
          ),
        ],
      ),
      body: unisAsync.when(
        data: (unis) {
          if (unis.isEmpty) {
            return const CourseEmptyState(
              icon: Icons.account_balance_rounded,
              title: 'No Universities',
              subtitle: 'Tap "Add University" to get started.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: unis.length,
            itemBuilder: (ctx, i) => UniversityTile(university: unis[i]),
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: kPrimary)),
        error: (e, _) => Center(
          child: Text('Error: $e', style: const TextStyle(color: kDanger)),
        ),
      ),
    );
  }

  Future<void> _showUniDialog(
    BuildContext context,
    WidgetRef ref,
    University? existing,
  ) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final repo = ref.read(rtdbRepositoryProvider);

    await showDialog(
      context: context,
      builder: (ctx) => AddCodeNameDialog(
        title: existing == null ? 'Add University' : 'Edit University',
        icon: Icons.account_balance_rounded,
        codeCtrl: codeCtrl,
        nameCtrl: nameCtrl,
        codeHint: 'e.g. ci',
        nameHint: 'e.g. Computer and Science',
        onSave: (code, name) async {
          await repo.setUniversityName(code, name);
        },
      ),
    );
  }
}
