import 'package:material_ui/material_ui.dart';

class ShimmerSkeleton extends StatefulWidget {
  final double height;
  final double borderRadius;
  final int itemCount;
  final Color? color;

  const ShimmerSkeleton({
    super.key,
    this.height = 80,
    this.borderRadius = 16,
    this.itemCount = 3,
    this.color,
  });

  @override
  State<ShimmerSkeleton> createState() => _ShimmerSkeletonState();
}

class _ShimmerSkeletonState extends State<ShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _shimmer = Tween<double>(begin: 0.3, end: 0.7).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, _) => Column(
        children: List.generate(
          widget.itemCount,
          (i) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: widget.height,
            decoration: BoxDecoration(
              color: (widget.color ?? const Color(0xFFF0F0F0)).withValues(
                alpha: _shimmer.value,
              ),
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
          ),
        ),
      ),
    );
  }
}
