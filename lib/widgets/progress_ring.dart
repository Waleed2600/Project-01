import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';
import '../utils/formatters.dart';

/// Circular progress ring for savings goals
class ProgressRing extends StatefulWidget {

  const ProgressRing({
    Key? key,
    required this.current,
    required this.target,
    this.size = 120,
    this.strokeWidth = 8,
    this.backgroundColor,
    this.progressColor,
    this.showPercentage = true,
    this.showValues = false,
    this.unit = '',
  }) : super(key: key);
  final double current;
  final double target;
  final double size;
  final double strokeWidth;
  final Color? backgroundColor;
  final Color? progressColor;
  final bool showPercentage;
  final bool showValues;
  final String unit;

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: DesignTokens.durationSlow,
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    // Start animation only if not reduced motion
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!AccessibilityHelper.isReducedMotionEnabled(context)) {
        _animationController.forward();
      } else {
        _animationController.value = 1.0;
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (widget.current / widget.target).clamp(0.0, 1.0);
    final percentage = (progress * 100).round();
    
    final bgColor = widget.backgroundColor ?? 
        theme.colorScheme.surfaceContainerHighest.withOpacity(0.3);
    final progressColor = widget.progressColor ?? theme.colorScheme.primary;

    return AccessibilityHelper.semanticsWrapper(
      label: AccessibilityHelper.progressSemanticLabel(
        widget.current,
        widget.target,
        widget.unit,
      ),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background circle
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: CircularProgressIndicator(
                value: 1.0,
                strokeWidth: widget.strokeWidth,
                backgroundColor: bgColor,
                valueColor: AlwaysStoppedAnimation<Color>(bgColor),
              ),
            ),
            // Progress circle
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: CircularProgressIndicator(
                    value: progress * _animation.value,
                    strokeWidth: widget.strokeWidth,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    strokeCap: StrokeCap.round,
                  ),
                );
              },
            ),
            // Center content
            _buildCenterContent(theme, percentage),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterContent(ThemeData theme, int percentage) {
    if (widget.showValues) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Formatters.compactCurrency(widget.current),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: DesignTokens.weightSemiBold,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            'of ${Formatters.compactCurrency(widget.target)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    if (widget.showPercentage) {
      return Text(
        '$percentage%',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: DesignTokens.weightBold,
          color: theme.colorScheme.onSurface,
        ),
        textAlign: TextAlign.center,
      );
    }

    return const SizedBox.shrink();
  }
}

/// Mini progress ring for compact displays
class MiniProgressRing extends StatelessWidget {

  const MiniProgressRing({
    Key? key,
    required this.progress,
    this.size = 24,
    this.strokeWidth = 3,
    this.progressColor,
  }) : super(key: key);
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clampedProgress = progress.clamp(0.0, 1.0);

    return AccessibilityHelper.semanticsWrapper(
      label: 'Progress: ${(clampedProgress * 100).round()}%',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            // Background
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
              ),
            ),
            // Progress
            CustomPaint(
              size: Size(size, size),
              painter: _MiniProgressPainter(
                progress: clampedProgress,
                color: progressColor ?? theme.colorScheme.primary,
                strokeWidth: strokeWidth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniProgressPainter extends CustomPainter {

  _MiniProgressPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });
  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2; // Start from top
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _MiniProgressPainter &&
        (oldDelegate.progress != progress ||
         oldDelegate.color != color ||
         oldDelegate.strokeWidth != strokeWidth);
  }
}