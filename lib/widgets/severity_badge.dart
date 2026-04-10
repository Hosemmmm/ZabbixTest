import 'package:flutter/material.dart';
import '../utils/theme.dart';

class SeverityBadge extends StatelessWidget {
  final String severity;
  final bool compact;

  const SeverityBadge({
    super.key,
    required this.severity,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = AppTheme.severityColor(severity);
    final fg = AppTheme.severityTextColor(severity);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? (isSmallScreen ? 5 : 6) : (isSmallScreen ? 8 : 10),
        vertical: compact ? (isSmallScreen ? 2 : 3) : (isSmallScreen ? 4 : 5),
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: bg.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        severity,
        style: TextStyle(
          color: fg,
          fontSize: compact
              ? (isSmallScreen ? 9 : 10)
              : (isSmallScreen ? 11 : 12),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}