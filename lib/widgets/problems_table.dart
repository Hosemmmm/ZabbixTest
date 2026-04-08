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
    final isMobile = MediaQuery.of(context).size.width < 768;

    if (groupedProblems.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          if (!isMobile) _TableHeader(),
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
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.headerBg,
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1.5)),
      ),
      child: const Row(
        children: [
          _HeaderCell('Severity', flex: 3),
          _HeaderCell('Recovery time', flex: 4),
          _HeaderCell('Status', flex: 3),
          _HeaderCell('Host', flex: 3),
          _HeaderCell('Problem', flex: 7),
          _HeaderCell('Duration', flex: 3),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final int flex;

  const _HeaderCell(this.label, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _ProblemCardMobile extends StatelessWidget {
  final Problem problem;

  const _ProblemCardMobile({required this.problem});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: InkWell(
        onTap: () => _showDetails(context, problem),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Severity and Status in one row
              Row(
                children: [
                  SeverityBadge(severity: problem.severity, compact: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      problem.isActive ? 'PROBLEM' : 'RESOLVED',
                      style: TextStyle(
                        color: problem.isActive
                            ? AppTheme.problemRed
                            : AppTheme.resolvedGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Host
              Text(
                problem.host,
                style: const TextStyle(
                  color: Color(0xFF5B9BD5),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              // Problem description
              Text(
                problem.problem,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Duration and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Duration: ${problem.duration ?? 'Ongoing'}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  if (problem.isResolved && problem.recoveryTime != null)
                    Text(
                      _formatTime(problem.recoveryTime!),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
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

  const _ProblemRow({required this.problem, required this.isEven});

  @override
  Widget build(BuildContext context) {
    final isActive = problem.isActive;
    final recoveryText = problem.isResolved && problem.recoveryTime != null
        ? _formatTime(problem.recoveryTime!)
        : '';

    return Container(
      decoration: BoxDecoration(
        color: isEven ? AppTheme.rowEven : AppTheme.rowOdd,
        border: const Border(
          bottom: BorderSide(color: AppTheme.divider, width: 0.5),
        ),
      ),
      child: InkWell(
        onTap: () => _showDetails(context, problem),
        child: SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              // Severity
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: SeverityBadge(severity: problem.severity, compact: true),
                ),
              ),

              // Recovery time
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text(
                    recoveryText,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),

              // Status
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text(
                    isActive ? 'PROBLEM' : 'RESOLVED',
                    style: TextStyle(
                      color: isActive
                          ? AppTheme.problemRed
                          : AppTheme.resolvedGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),

              // Info (disabled icon to reduce visual noise)
              const Expanded(
                flex: 2,
                child: SizedBox.shrink(),
              ),

              // Host
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text(
                    problem.host,
                    style: const TextStyle(
                      color: Color(0xFF5B9BD5),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              // Problem description
              Expanded(
                flex: 7,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text(
                    problem.problem,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              // Duration
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text(
                    problem.duration ?? '',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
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