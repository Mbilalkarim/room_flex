class DashboardStats {
  final String primaryLabel;
  final double primaryValue;
  final String secondaryLabel;
  final int secondaryValue;
  final String tertiaryLabel;
  final int tertiaryValue;
  final String quaternaryLabel;
  final int quaternaryValue;
  final List<ChartPoint> chartData;

  DashboardStats({
    required this.primaryLabel,
    required this.primaryValue,
    required this.secondaryLabel,
    required this.secondaryValue,
    required this.tertiaryLabel,
    required this.tertiaryValue,
    required this.quaternaryLabel,
    required this.quaternaryValue,
    required this.chartData,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    // The API wraps stats in 'stats' key already?
    // Let's verify standard Response structure in DataSource.
    // Ideally, DataSource passes `data['stats']` here.

    // BUT controller returns:
    // data: { stats: { ... }, chart_data: [ ... ] }

    // So this model should likely handle the merging or we pass "data" which contains both.

    final stats = json['stats'] ?? {};
    final chart = (json['chart_data'] as List?) ?? [];

    return DashboardStats(
      primaryLabel: stats['primary_label'] ?? 'Revenue',
      primaryValue: (stats['primary_value'] as num?)?.toDouble() ?? 0.0,
      secondaryLabel: stats['secondary_label'] ?? 'Managers',
      secondaryValue: stats['secondary_value'] ?? 0,
      tertiaryLabel: stats['tertiary_label'] ?? 'Properties',
      tertiaryValue: stats['tertiary_value'] ?? 0,
      quaternaryLabel: stats['quaternary_label'] ?? 'Tenants',
      quaternaryValue: stats['quaternary_value'] ?? 0,
      chartData: chart.map((c) => ChartPoint.fromJson(c)).toList(),
    );
  }
}

class ChartPoint {
  final String name;
  final double revenue;
  final int tenants;

  ChartPoint({
    required this.name,
    required this.revenue,
    required this.tenants,
  });

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    return ChartPoint(
      name: json['name'] ?? '',
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      tenants: json['tenants'] ?? 0,
    );
  }
}

class ActivityLog {
  final String id;
  final String description;
  final String event; // e.g. created_property
  final DateTime createdAt;
  // properties? causer?

  ActivityLog({
    required this.id,
    required this.description,
    required this.event,
    required this.createdAt,
  });

  String get title {
    // Convert 'room_assigned' to 'Room Assigned'
    return event
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String get type {
    if (event.contains('tenant')) return 'tenant';
    if (event.contains('payment')) return 'payment';
    if (event.contains('complaint')) return 'complaint';
    if (event.contains('maintenance')) return 'maintenance';
    return 'info';
  }

  String get formattedTime {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: json['id']?.toString() ?? '',
      description: json['description'] ?? '',
      event: json['event'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}
