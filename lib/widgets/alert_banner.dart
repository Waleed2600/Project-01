import 'package:flutter/material.dart';

enum AlertSeverity { info, warning, critical }

class AlertBanner extends StatelessWidget {

  const AlertBanner({
    Key? key,
    required this.title,
    required this.message,
    this.severity = AlertSeverity.info,
  }) : super(key: key);
  final String title;
  final String message;
  final AlertSeverity severity;

  Color _bgColor(BuildContext context) {
    switch (severity) {
      case AlertSeverity.warning:
        return Colors.orange.shade100;
      case AlertSeverity.critical:
        return Colors.red.shade100;
      case AlertSeverity.info:
        return Theme.of(context).colorScheme.primary.withOpacity(0.06);
    }
  }

  Color _iconColor() {
    switch (severity) {
      case AlertSeverity.warning:
        return Colors.orange.shade800;
      case AlertSeverity.critical:
        return Colors.red.shade800;
      case AlertSeverity.info:
        return Colors.blue.shade700;
    }
  }

  IconData _iconData() {
    switch (severity) {
      case AlertSeverity.warning:
        return Icons.warning_amber_rounded;
      case AlertSeverity.critical:
        return Icons.error_outline;
      case AlertSeverity.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      label: '$title: $message',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _bgColor(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(_iconData(), color: _iconColor()),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
