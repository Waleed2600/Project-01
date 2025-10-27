import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';

/// Section header widget with optional count and action button
class SectionHeader extends StatelessWidget {

  const SectionHeader({
    Key? key,
    required this.title,
    this.count,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(
      horizontal: DesignTokens.space4,
      vertical: DesignTokens.space3,
    ),
  }) : super(key: key);
  final String title;
  final int? count;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAction = actionLabel != null && onAction != null;

    return AccessibilityHelper.semanticsWrapper(
      label: _buildSemanticLabel(),
      header: true,
      child: Padding(
        padding: padding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: DesignTokens.weightSemiBold,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: DesignTokens.space2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.space2,
                        vertical: DesignTokens.space1,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
                      ),
                      child: Text(
                        count.toString(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: DesignTokens.weightMedium,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (hasAction)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.space3,
                    vertical: DesignTokens.space1,
                  ),
                ),
                child: Text(actionLabel!),
              ),
          ],
        ),
      ),
    );
  }

  String _buildSemanticLabel() {
    final countText = count != null ? ' with $count items' : '';
    final actionText = actionLabel != null ? ', $actionLabel button available' : '';
    return '$title section$countText$actionText';
  }
}