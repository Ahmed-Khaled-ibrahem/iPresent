import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/light_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../../models/university_model.dart';
import '../../../../../providers/rtdb_providers.dart';

class DetailsStep extends ConsumerStatefulWidget {
  final TextEditingController phoneIdCtrl;
  final TextEditingController phoneModelCtrl;
  final TextEditingController levelCodeCtrl;

  const DetailsStep({
    super.key,
    required this.levelCodeCtrl,
    required this.phoneIdCtrl,
    required this.phoneModelCtrl,
  });

  @override
  ConsumerState<DetailsStep> createState() => _DetailsStepState();
}

class _DetailsStepState extends ConsumerState<DetailsStep> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LSectionHeader('Academic Details'),
        const SizedBox(height: 12),
        Container(
          decoration: kLCard(),
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Level Code',
                  controller: widget.levelCodeCtrl,
                  prefixIcon: Icons.layers_rounded,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () async {
                  final codes = await ref.read(allLevelCodesProvider.future);
                  final selected = await _showSelectionDialog(context, codes);
                  if (selected != null) {
                    setState(() => widget.levelCodeCtrl.text = selected);
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: kPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Select',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const LSectionHeader('Device Information (Optional)'),
        const SizedBox(height: 12),
        Container(
          decoration: kLCard(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppTextField(
                label: 'Phone Model',
                controller: widget.phoneModelCtrl,
                prefixIcon: Icons.phone_android_rounded,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Phone ID',
                controller: widget.phoneIdCtrl,
                prefixIcon: Icons.fingerprint_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kPrimaryGlow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kPrimary.withOpacity(0.2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_rounded, color: kPrimary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Review all information before submitting. Account creation uses Firebase Authentication.',
                  style: TextStyle(
                    color: kPrimary,
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<String?> _showSelectionDialog(
    BuildContext context,
    List<String> items,
  ) {
    return showDialog<String>(
      context: context,
      builder: (context) {
        final uni = ref.watch(universitiesStreamProvider);
        return uni.when(
          data: (data) {
            return AlertDialog(
              backgroundColor: kLSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Pick Level',
                style: TextStyle(
                  color: kLTextPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: SizedBox(
                width: 400,
                height: 400,
                child: items.isEmpty
                    ? const Center(child: Text('No levels found'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final uniLevel = getLevelInfo(item, data);
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            title: Text(
                              uniLevel['university'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              '${uniLevel['programme']} • ${uniLevel['level']}',
                              style: const TextStyle(
                                color: kLTextSecondary,
                                fontSize: 11,
                              ),
                            ),
                            onTap: () => Navigator.pop(context, item),
                          );
                        },
                      ),
              ),
            );
          },
          error: (e, _) => AlertDialog(
            title: const Text('Error'),
            content: Text(e.toString()),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
  Map<String, String> getLevelInfo(String? code, List<University> unis) {
    if (code == null) return {};
    final uniCode = code.split('/')[0];
    final progCode = code.split('/')[1];
    final levelCode = code.split('/')[2];

    final uni = unis.firstWhere((u) => u.code == uniCode);
    final prog = uni.programmes.firstWhere((p) => p.code == progCode);
    final level = prog.levels.firstWhere((l) => l.code == levelCode);

    return {
      'university': uni.name,
      'programme': prog.name,
      'level': level.name,
    };

    return {'university': 'Unknown', 'programme': 'Unknown', 'level': 'Unknown'};
  }

}
