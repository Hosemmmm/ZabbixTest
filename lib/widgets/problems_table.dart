import 'package:flutter/material.dart';
import '../models/problem.dart';
import '../utils/theme.dart';
import 'severity_badge.dart';

class ProblemsTable extends StatelessWidget {
  final List<Problem> problems;

  const ProblemsTable({super.key, required this.problems});

  Map<String, List<Problem>> _groupProblems() {
    final grouped = <String, List<Problem>>{};
    for (final problem in problems) {
      final group = problem.hostGroup.isEmpty ? 'Ungrouped' : problem.hostGroup;
      grouped.putIfAbsent(group, () => []).add(problem);
    }
    final sorted = <String, List<Problem>>{};
    for (final key in grouped.keys.toList()..sort()) {
      sorted[key] = grouped[key]!;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final groupedProblems = _groupProblems();
    final screenWidth = MediaQuery.of(context).size.width;
    // Mobile: < 600, Tablet: 600-1024, Desktop: > 1024
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    if (groupedProblems.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          if (!isMobile) _TableHeader(isTablet: isTablet),
          ...groupedProblems.entries.expand((entry) {
            final groupProblems = entry.value;

            return [
              ...groupProblems.asMap().entries.map((problemEntry) {
                return isMobile
                    ? _ProblemCardMobile(
                        problem: problemEntry.value,
                      )
                    : _ProblemRow(
                        problem: problemEntry.value,
                        isEven: problemEntry.key % 2 == 0,
                        isTablet: isTablet,
                      );
              }),
            ];
          }),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final bool isTablet;

  const _TableHeader({this.isTablet = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: const BoxDecoration(
        color: AppTheme.headerBg,
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: isTablet ? 40 : 50,
            child: const _HeaderCell('Severity'),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: isTablet ? 60 : 70,
            child: const _HeaderCell('Recovery'),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: isTablet ? 70 : 90,
            child: const _HeaderCell('Status'),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: isTablet ? 70 : 90,
            child: const _HeaderCell('Host'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: const _HeaderCell('Problem'),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: isTablet ? 60 : 70,
            child: const _HeaderCell('Duration'),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;

  const _HeaderCell(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }
}

class _ProblemCardMobile extends StatelessWidget {
  final Problem problem;

  const _ProblemCardMobile({required this.problem});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth < 360 ? 8.0 : 12.0;
    final fontSize12 = screenWidth < 360 ? 11.0 : 12.0;
    final fontSize13 = screenWidth < 360 ? 12.0 : 13.0;

    return Container(
      margin: EdgeInsets.all(padding * 0.67),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: GestureDetector(
        onTap: () => _showDetails(context, problem),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              // Severity and Status in one row
              Row(
                spacing: 8,
                children: [
                  SeverityBadge(severity: problem.severity, compact: true),
                  Expanded(
                    child: Text(
                      problem.isActive ? 'PROBLEM' : 'RESOLVED',
                      style: TextStyle(
                        color: problem.isActive
                            ? AppTheme.problemRed
                            : AppTheme.resolvedGreen,
                        fontSize: fontSize12,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              // Host
              Text(
                problem.host,
                style: TextStyle(
                  color: const Color(0xFF5B9BD5),
                  fontSize: fontSize13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              // Problem description
              Text(
                problem.problem,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: fontSize12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              // Duration and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      'Duration: ${problem.duration ?? 'Ongoing'}',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: fontSize12 - 1,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (problem.isResolved && problem.recoveryTime != null)
                    Text(
                      _formatTime(problem.recoveryTime!),
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: fontSize12 - 2,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime recoveryTime) {
    final h = recoveryTime.hour.toString().padLeft(2, '0');
    final m = recoveryTime.minute.toString().padLeft(2, '0');
    final s = recoveryTime.second.toString().padLeft(2, '0');
    final day = recoveryTime.day.toString().padLeft(2, '0');
    final mon = recoveryTime.month.toString().padLeft(2, '0');
    return '${recoveryTime.year}-$mon-$day $h:$m:$s';
  }

  void _showDetails(BuildContext context, Problem p) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ProblemDetailSheet(problem: p),
    );
  }
}

class _ProblemRow extends StatelessWidget {
  final Problem problem;
  final bool isEven;
  final bool isTablet;

  const _ProblemRow({
    required this.problem,
    required this.isEven,
    this.isTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = problem.isActive;
    final recoveryText = problem.isResolved && problem.recoveryTime != null
        ? _formatTime(problem.recoveryTime!)
        : '';

    return GestureDetector(
      onTap: () => _showDetails(context, problem),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isEven ? AppTheme.rowEven : AppTheme.rowOdd,
          border: const Border(
            bottom: BorderSide(color: AppTheme.divider, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            // Severity
            SizedBox(
              width: isTablet ? 40 : 50,
              child: SeverityBadge(severity: problem.severity, compact: true),
            ),
            const SizedBox(width: 8),

            // Recovery time
            SizedBox(
              width: isTablet ? 60 : 70,
              child: Text(
                recoveryText,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 9,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8),

            // Status
            SizedBox(
              width: isTablet ? 70 : 90,
              child: Text(
                isActive ? 'PROBLEM' : 'RESOLVED',
                style: TextStyle(
                  color: isActive
                      ? AppTheme.problemRed
                      : AppTheme.resolvedGreen,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8),

            // Host
            SizedBox(
              width: isTablet ? 70 : 90,
              child: Text(
                problem.host,
                style: const TextStyle(
                  color: Color(0xFF5B9BD5),
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8),

            // Problem description - flexible
            Expanded(
              child: Text(
                problem.problem,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 9,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8),

            // Duration
            SizedBox(
              width: isTablet ? 60 : 70,
              child: Text(
                problem.duration ?? '',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 9,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime recoveryTime) {
    final h = recoveryTime.hour.toString().padLeft(2, '0');
    final m = recoveryTime.minute.toString().padLeft(2, '0');
    final s = recoveryTime.second.toString().padLeft(2, '0');
    final day = recoveryTime.day.toString().padLeft(2, '0');
    final mon = recoveryTime.month.toString().padLeft(2, '0');
    return '${recoveryTime.year}-$mon-$day $h:$m:$s';
  }

  void _showDetails(BuildContext context, Problem p) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ProblemDetailSheet(problem: p),
    );
  }
}

class _ProblemDetailSheet extends StatelessWidget {
  final Problem problem;

  const _ProblemDetailSheet({required this.problem});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SeverityBadge(severity: problem.severity),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  problem.host,
                  style: const TextStyle(
                    color: Color(0xFF5B9BD5),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                problem.isActive ? 'PROBLEM' : 'RESOLVED',
                style: TextStyle(
                  color: problem.isActive
                      ? AppTheme.problemRed
                      : AppTheme.resolvedGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            problem.problem,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.divider),
          _DetailRow('Host Group', problem.hostGroup),
          _DetailRow('Started', problem.problemTime?.toString() ?? 'N/A'),
          if (problem.recoveryTime != null)
            _DetailRow('Recovered', problem.recoveryTime.toString()),
          _DetailRow('Duration', problem.duration ?? 'Ongoing'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}