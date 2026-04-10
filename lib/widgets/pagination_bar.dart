import 'package:flutter/material.dart';
import '../utils/theme.dart';

class PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int startRecord;
  final int endRecord;
  final int totalRecords;
  final VoidCallback onFirst;
  final VoidCallback onLast;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final void Function(int page) onPage;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.startRecord,
    required this.endRecord,
    required this.totalRecords,
    required this.onFirst,
    required this.onLast,
    required this.onPrev,
    required this.onNext,
    required this.onPage,
  });

  /// Build visible page numbers window (exactly 5 at a time: 1-5, 6-10, etc)
  List<int> _visiblePages() {
    const windowSize = 5;
    if (totalPages <= windowSize) {
      return List.generate(totalPages, (i) => i + 1);
    }

    // Start from the first page of the current window
    int start = ((currentPage - 1) ~/ windowSize) * windowSize + 1;
    int end = start + windowSize - 1;

    // Cap the end to totalPages
    if (end > totalPages) {
      end = totalPages;
    }

    return List.generate(end - start + 1, (i) => start + i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = _visiblePages();
    final canPrev = currentPage > 1;
    final canNext = currentPage < totalPages;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Divider
        Container(height: 1, color: AppTheme.divider),

        // Pagination row
        LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              color: AppTheme.headerBg,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 8 : 12,
                vertical: isMobile ? 6 : 8,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth - 16,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _NavButton(
                          label: 'First',
                          onTap: canPrev ? onFirst : null,
                          isText: true,
                          compact: isMobile,
                        ),
                        SizedBox(width: isMobile ? 2 : 4),
                        _NavButton(
                          label: '‹',
                          onTap: canPrev ? onPrev : null,
                          isIcon: true,
                          compact: isMobile,
                        ),
                        SizedBox(width: isMobile ? 4 : 8),
                        // Page numbers
                        ...pages.map((p) => Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 1 : 2,
                              ),
                              child: _PageButton(
                                page: p,
                                isActive: p == currentPage,
                                onTap: () => onPage(p),
                                compact: isMobile,
                              ),
                            )),
                        SizedBox(width: isMobile ? 4 : 8),
                        _NavButton(
                          label: '›',
                          onTap: canNext ? onNext : null,
                          isIcon: true,
                          compact: isMobile,
                        ),
                        SizedBox(width: isMobile ? 2 : 4),
                        _NavButton(
                          label: 'Last',
                          onTap: canNext ? onLast : null,
                          isText: true,
                          compact: isMobile,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        // Record count
        Container(
          color: AppTheme.surface,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 16,
            vertical: isMobile ? 4 : 6,
          ),
          child: Text(
            totalRecords == 0
                ? 'No records found'
                : 'Displaying $startRecord to $endRecord of $totalRecords found',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: isMobile ? 10 : 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isText;
  final bool isIcon;
  final bool compact;

  const _NavButton({
    required this.label,
    this.onTap,
    this.isText = false,
    this.isIcon = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? (isIcon ? 6 : 8) : (isIcon ? 8 : 10),
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: enabled ? AppTheme.surfaceVariant : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: enabled ? AppTheme.border : AppTheme.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: enabled ? AppTheme.textPrimary : AppTheme.textMuted,
            fontSize: compact ? (isIcon ? 14 : 10) : (isIcon ? 16 : 12),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  final int page;
  final bool isActive;
  final VoidCallback onTap;
  final bool compact;

  const _PageButton({
    required this.page,
    required this.isActive,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isActive ? null : onTap,
      child: Container(
        constraints: BoxConstraints(
          minWidth: compact ? 28 : 32,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryRed : AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isActive ? AppTheme.crimson : AppTheme.border,
          ),
        ),
        child: Text(
          '$page',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? Colors.white : AppTheme.textSecondary,
            fontSize: compact ? 10 : 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}