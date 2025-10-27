import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';

/// Skeleton loading box with shimmer effect
class SkeletonBox extends StatefulWidget {

  const SkeletonBox({
    Key? key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.shimmer = true,
  }) : super(key: key);

  /// Create a skeleton for text lines
  const SkeletonBox.text({
    Key? key,
    this.width = double.infinity,
    this.height = 16,
    this.shimmer = true,
  })  : borderRadius = const BorderRadius.all(Radius.circular(DesignTokens.radiusXs)),
        super(key: key);

  /// Create a skeleton for circular avatars
  const SkeletonBox.circle({
    Key? key,
    required double size,
    this.shimmer = true,
  })  : width = size,
        height = size,
        borderRadius = const BorderRadius.all(Radius.circular(DesignTokens.radiusFull)),
        super(key: key);

  /// Create a skeleton for rectangular cards
  const SkeletonBox.card({
    Key? key,
    this.width = double.infinity,
    this.height = 120,
    this.shimmer = true,
  })  : borderRadius = const BorderRadius.all(Radius.circular(DesignTokens.radiusMd)),
        super(key: key);
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool shimmer;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: DesignTokens.durationSlow * 2,
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    if (widget.shimmer) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = AccessibilityHelper.isReducedMotionEnabled(context);

    if (reducedMotion) {
      return _buildStaticSkeleton(theme);
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(
              widget.shimmer ? _animation.value : 0.3,
            ),
            borderRadius: widget.borderRadius ??
                BorderRadius.circular(DesignTokens.radiusXs),
          ),
        );
      },
    );
  }

  Widget _buildStaticSkeleton(ThemeData theme) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: widget.borderRadius ??
            BorderRadius.circular(DesignTokens.radiusXs),
      ),
    );
  }
}

/// Skeleton list item for transaction loading
class SkeletonTransactionCard extends StatelessWidget {
  const SkeletonTransactionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AccessibilityHelper.semanticsWrapper(
      label: 'Loading transaction',
      child: Card(
        child: Padding(
          padding: DesignTokens.paddingAll4,
          child: const Row(
            children: [
              SkeletonBox.circle(size: 40),
              SizedBox(width: DesignTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox.text(width: 120, height: 16),
                    SizedBox(height: DesignTokens.space1),
                    SkeletonBox.text(width: 80, height: 14),
                  ],
                ),
              ),
              SkeletonBox.text(width: 60, height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton grid for dashboard cards
class SkeletonDashboard extends StatelessWidget {
  const SkeletonDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return AccessibilityHelper.semanticsWrapper(
      label: 'Loading dashboard',
      child: const Column(
        children: [
          SkeletonBox.card(height: 120),
          SizedBox(height: DesignTokens.space4),
          Row(
            children: [
              Expanded(child: SkeletonBox.card(height: 80)),
              SizedBox(width: DesignTokens.space3),
              Expanded(child: SkeletonBox.card(height: 80)),
            ],
          ),
          SizedBox(height: DesignTokens.space4),
          SkeletonBox.card(height: 200),
        ],
      ),
    );
  }
}