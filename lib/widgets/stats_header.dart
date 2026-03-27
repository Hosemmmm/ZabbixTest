import 'package:flutter/material.dart';
import '../models/problem.dart';
import '../utils/theme.dart';

class StatsHeader extends StatelessWidget {
  final Stats? stats;

  const StatsHeader({super.key, this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppTheme.headerBg,
        border: Border(bottom: BorderSide(color: AppTheme.divider)),
      ),
      child: Row(
        children: [
          _StatChip(
            label: 'Disaster',
            count: stats?.disasterCount ?? 0,
            color: AppTheme.disasterBg,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'High',
            count: stats?.highCount ?? 0,
            color: AppTheme.highBg,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'Average',
            count: stats?.averageCount ?? 0,
            color: AppTheme.averageBg,
          ),
          const Spacer(),
          _StatChip(
            label: 'Active',
            count: stats?.activeProblems ?? 0,
            color: AppTheme.problemRed,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'Resolved',
            count: stats?.resolved ?? 0,
            color: AppTheme.resolvedGreen,
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}