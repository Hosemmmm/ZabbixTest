import 'package:flutter/foundation.dart';
import '../models/problem.dart';
import '../services/api_service.dart';

enum LoadState { idle, loading, loaded, error }

class ProblemsProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Problem> _problems = [];
  Pagination? _pagination;
  Stats? _stats;
  List<String> _groups = [];

  LoadState _state = LoadState.idle;
  LoadState _statsState = LoadState.idle;
  String _errorMessage = '';
  String _statsErrorMessage = '';

  int _currentPage = 1;
  String _searchQuery = '';
  String _selectedGroup = '';

  bool _isRefreshing = false;

  // Getters
  List<Problem> get problems => _problems;
  Pagination? get pagination => _pagination;
  Stats? get stats => _stats;
  List<String> get groups => _groups;
  LoadState get state => _state;
  LoadState get statsState => _statsState;
  String get errorMessage => _errorMessage;
  String get statsErrorMessage => _statsErrorMessage;
  int get currentPage => _currentPage;
  String get searchQuery => _searchQuery;
  String get selectedGroup => _selectedGroup;
  bool get isRefreshing => _isRefreshing;
  bool get isLoading => _state == LoadState.loading;
  bool get hasError => _state == LoadState.error;
  bool get statsHasError => _statsState == LoadState.error;

  Future<void> initialize() async {
    await Future.wait([
      fetchGroups(),
      fetchStats(),
      fetchProblems(),
    ]);
  }

  /// Retry an operation with exponential backoff
  Future<T> _retryWithBackoff<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      try {
        return await operation();
      } catch (e) {
        if (i == maxRetries - 1) rethrow;
        // Wait before retrying: 500ms, 1s, 2s
        final delayMs = 500 * (1 << i); // Exponential backoff
        await Future.delayed(Duration(milliseconds: delayMs));
        print('Retrying operation (attempt ${i + 2}/$maxRetries after ${delayMs}ms)');
      }
    }
    throw Exception('Max retries exceeded');
  }

  Future<void> fetchProblems({bool refresh = false}) async {
    if (refresh) {
      _isRefreshing = true;
      notifyListeners();
    } else {
      _state = LoadState.loading;
      notifyListeners();
    }

    try {
      final response = await _api.getProblems(
        page: _currentPage,
        search: _searchQuery,
        group: _selectedGroup,
      );
      _problems = response.data;
      _pagination = response.pagination;
      _state = LoadState.loaded;
      _errorMessage = '';
    } catch (e) {
      _state = LoadState.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> fetchStats() async {
    _statsState = LoadState.loading;
    notifyListeners();
    try {
      _stats = await _api.getStats();
      _statsState = LoadState.loaded;
      _statsErrorMessage = '';
    } catch (e) {
      _statsState = LoadState.error;
      _statsErrorMessage = e.toString().replaceFirst('Exception: ', '');
      print('Stats fetch error: $e');
    }
    notifyListeners();
  }

  Future<void> fetchGroups() async {
    try {
      _groups = await _api.getGroups();
      notifyListeners();
    } catch (_) {}
  }

  void onSearch(String query) {
    _searchQuery = query;
    _currentPage = 1;
    fetchProblems();
  }

  void onGroupFilter(String group) {
    _selectedGroup = group;
    _currentPage = 1;
    fetchProblems();
  }

  void clearSearch() {
    _searchQuery = '';
    _selectedGroup = '';
    _currentPage = 1;
    fetchProblems();
  }

  void goToPage(int page) {
    if (_pagination == null) return;
    if (page < 1 || page > _pagination!.totalPages) return;
    if (page == _currentPage) return;
    _currentPage = page;
    fetchProblems();
  }

  void nextPage() {
    if (_pagination == null) return;
    if (_currentPage < _pagination!.totalPages) {
      goToPage(_currentPage + 1);
    }
  }

  void prevPage() {
    if (_currentPage > 1) {
      goToPage(_currentPage - 1);
    }
  }

  void firstPage() => goToPage(1);

  void lastPage() {
    if (_pagination != null) goToPage(_pagination!.totalPages);
  }

  Future<void> refresh() async {
    await Future.wait([fetchStats(), fetchProblems(refresh: true)]);
  }
}