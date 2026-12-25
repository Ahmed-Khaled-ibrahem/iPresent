import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/light_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../group_selector_bottom_sheet.dart';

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
                  final selectedId = await showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const GroupSelectorBottomSheet(),
                  );
                  if (selectedId != null) {
                    setState(() => widget.levelCodeCtrl.text = selectedId);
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
            border: Border.all(color: kPrimary.withValues(alpha: 0.2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_rounded, color: kPrimary, size: 20),
              SizedBox(width: 12),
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

  // Future<String?> _showSelectionDialog(
  //   BuildContext context,
  // ) {
  //   return showDialog<String>(
  //     context: context,
  //     builder: (context) {
  //
  //     },
  //   );
  // }
}
