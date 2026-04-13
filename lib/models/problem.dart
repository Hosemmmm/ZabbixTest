class Problem {
  final int eventId;
  final String host;
  final String hostGroup;
  final String problem;
  final String severity;
  final int severityNum;
  final String alertStatus;
  final DateTime? problemTime;
  final DateTime? recoveryTime;
  final int? recoveryTimestamp;
  final String? duration;
  final String? recoveryDuration;
  final int? durationSeconds;

  const Problem({
    required this.eventId,
    required this.host,
    required this.hostGroup,
    required this.problem,
    required this.severity,
    required this.severityNum,
    required this.alertStatus,
    this.problemTime,
    this.recoveryTime,
    this.recoveryTimestamp,
    this.duration,
    this.recoveryDuration,
    this.durationSeconds,
  });

  factory Problem.fromJson(Map<String, dynamic> json) {
    // Parse recovery time from Unix timestamp in local timezone
    DateTime? recoveryDateTime;
    if (json['recovery_timestamp'] != null) {
      final timestamp = json['recovery_timestamp'] as int;
      recoveryDateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    }

    return Problem(
      eventId: json['event_id'] ?? 0,
      host: json['host'] ?? '',
      hostGroup: json['host_group'] ?? '',
      problem: json['problem'] ?? '',
      severity: json['severity'] ?? 'Unknown',
      severityNum: json['severity_num'] ?? 0,
      alertStatus: json['alert_status'] ?? 'UNKNOWN',
      problemTime: json['problem_time'] != null
          ? DateTime.tryParse(json['problem_time'])
          : null,
      recoveryTime: recoveryDateTime,
      recoveryTimestamp: json['recovery_timestamp'],
      duration: json['duration'],
      recoveryDuration: json['recovery_duration'],
      durationSeconds: json['duration_seconds'],
    );
  }

  bool get isActive => alertStatus == 'PROBLEM';
  bool get isResolved => alertStatus == 'RESOLVED';

  /// Format duration in HH:MM:SS format (e.g., "00:03:03", "20:23:45")
  String get formattedRecoveryDuration {
    final seconds = durationSeconds ?? 0;
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$secs';
  }
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalRecords;
  final int startRecord;
  final int endRecord;
  final int pageSize;

  const Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalRecords,
    required this.startRecord,
    required this.endRecord,
    required this.pageSize,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] ?? 1,
      totalPages: json['total_pages'] ?? 1,
      totalRecords: json['total_records'] ?? 0,
      startRecord: json['start_record'] ?? 0,
      endRecord: json['end_record'] ?? 0,
      pageSize: json['page_size'] ?? 20,
    );
  }
}

class ProblemsResponse {
  final List<Problem> data;
  final Pagination pagination;

  const ProblemsResponse({required this.data, required this.pagination});

  factory ProblemsResponse.fromJson(Map<String, dynamic> json) {
    return ProblemsResponse(
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Problem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
          json['pagination'] as Map<String, dynamic>? ?? {}),
    );
  }
}

class Stats {
  final int totalEvents;
  final int activeProblems;
  final int resolved;
  final int disasterCount;
  final int highCount;
  final int averageCount;

  const Stats({
    required this.totalEvents,
    required this.activeProblems,
    required this.resolved,
    required this.disasterCount,
    required this.highCount,
    required this.averageCount,
  });

  factory Stats.fromJson(Map<String, dynamic> json) {
    // Helper function to convert both string and int values to int
    int toInt(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return Stats(
      totalEvents: toInt(json['total_events']),
      activeProblems: toInt(json['active_problems']),
      resolved: toInt(json['resolved']),
      disasterCount: toInt(json['disaster_count']),
      highCount: toInt(json['high_count']),
      averageCount: toInt(json['average_count']),
    );
  }
}