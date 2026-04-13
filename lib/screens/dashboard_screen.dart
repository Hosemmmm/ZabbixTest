import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/problems_provider.dart';
import '../utils/theme.dart';
import '../widgets/problems_table.dart';
import '../widgets/pagination_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  Timer? _autoRefreshTimer;
  String? _selectedGroup;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProblemsProvider>().initialize();
      _startAutoRefresh();
    });
  }

  void _startAutoRefresh() {
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (mounted) context.read<ProblemsProvider>().refresh();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 800), () {
      context.read<ProblemsProvider>().onSearch(value);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _selectedGroup = null);
    context.read<ProblemsProvider>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<ProblemsProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                // Zabbix title with red background
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 65, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD84444), // Zabbix red
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Zabbix',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                  ),
                ),

                // Search & filter bar at top
                _SearchBar(
                  controller: _searchController,
                  selectedGroup: _selectedGroup,
                  groups: provider.groups,
                  onChanged: _onSearchChanged,
                  onClear: _clearSearch,
                  onGroupSelected: (group) {
                    setState(() => _selectedGroup = group);
                    provider.onGroupFilter(group ?? '');
                  },
                ),

                // Table area (expanded)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _buildTableArea(provider),
                  ),
                ),

                // Pagination at bottom
                if (provider.pagination != null &&
                    !provider.isLoading &&
                    !provider.hasError)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: PaginationBar(
                      currentPage: provider.currentPage,
                      totalPages: provider.pagination!.totalPages,
                      startRecord: provider.pagination!.startRecord,
                      endRecord: provider.pagination!.endRecord,
                      totalRecords: provider.pagination!.totalRecords,
                      onFirst: provider.firstPage,
                      onLast: provider.lastPage,
                      onPrev: provider.prevPage,
                      onNext: provider.nextPage,
                      onPage: provider.goToPage,
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTableArea(ProblemsProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryRed),
      );
    }

    if (provider.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTheme.problemRed,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Connection Error',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => provider.fetchProblems(),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (provider.problems.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppTheme.resolvedGreen,
              size: 48,
            ),
            SizedBox(height: 12),
            Text(
              'No problems found',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: ProblemsTable(problems: provider.problems),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String? selectedGroup;
  final List<String> groups;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final ValueChanged<String?> onGroupSelected;

  const _SearchBar({
    required this.controller,
    required this.selectedGroup,
    required this.groups,
    required this.onChanged,
    required this.onClear,
    required this.onGroupSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: const Color(0xFFFFFFFF),
      child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: 'Search by host or host group...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppTheme.textMuted,
                  size: 18,
                ),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        color: AppTheme.textMuted,
                        onPressed: onClear,
                      )
                    : null,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: groups.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: selectedGroup,
                        hint: const Text(
                          'All Groups',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        dropdownColor: AppTheme.surfaceVariant,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 12,
                        ),
                        iconEnabledColor: AppTheme.textMuted,
                        isDense: true,
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Groups'),
                          ),
                          ...groups.map((g) => DropdownMenuItem<String>(
                                value: g,
                                child: Text(g),
                              )),
                        ],
                        onChanged: onGroupSelected,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
  }

  Widget _buildMobileLayout() {
    return Column(
      spacing: 8,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: 'Search host or group...',
            prefixIcon: const Icon(
              Icons.search,
              color: AppTheme.textMuted,
              size: 18,
            ),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    color: AppTheme.textMuted,
                    onPressed: onClear,
                  )
                : null,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        if (groups.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: selectedGroup,
                hint: const Text(
                  'All Groups',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
                dropdownColor: AppTheme.surfaceVariant,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                ),
                iconEnabledColor: AppTheme.textMuted,
                isDense: true,
                isExpanded: true,
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Groups'),
                  ),
                  ...groups.map((g) => DropdownMenuItem<String>(
                        value: g,
                        child: Text(g),
                      )),
                ],
                onChanged: onGroupSelected,
              ),
            ),
          ),
      ],
    );
  }
}