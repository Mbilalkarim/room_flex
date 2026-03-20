import 'package:flutter/material.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/utils/currency_utils.dart'; // Ensure this exists or I'll implement formatter
import '../../domain/repository/dashboard_repository.dart';
import '../../data/models/dashboard_models.dart';

class AdminDashboardProvider with ChangeNotifier {
  final DashboardRepository? repository;

  AdminDashboardProvider({this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Summary data
  int totalProperties = 0;
  int totalUnits = 0;
  double occupancyRate = 0.0;
  String todayExpected = "0";

  // Financial data
  Map<String, dynamic> revenueData = {"amount": "0", "change": ""};
  Map<String, dynamic> overdueData = {"amount": "0", "tenants": "0"};

  // Featured properties
  List<Map<String, dynamic>> featuredProperties =
      []; // To be filled from PropertiesProvider or separate call

  // Recent activities
  List<ActivityLog> recentActivities = [];

  // Alerts
  List<Map<String, dynamic>> alerts = [];

  /// Load dashboard data
  Future<void> loadDashboardData() async {
    try {
      // OVERRIDE FOR DUMMY DATA AS REQUESTED BY USER
      totalProperties = 3;
      totalUnits = 39;
      occupancyRate = 82.0;
      todayExpected = "₹12,500";

      revenueData = {"amount": "₹4.5L", "change": "+12%"};

      overdueData = {"amount": "₹15,000", "tenants": "2"};

      featuredProperties = [
        {
          'id': 'prop-1',
          'name': 'Sunset Apartments',
          'image':
              'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=500',
          'occupancy': '85%',
          'units': 15,
        },
        {
          'id': 'prop-2',
          'name': 'Green Valley Villa',
          'image':
              'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=500',
          'occupancy': '100%',
          'units': 4,
        },
      ];

      recentActivities = [
        ActivityLog(
          id: '1',
          description: 'John Doe paid rent for Sunset Apartments',
          event: 'payment_received',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        ActivityLog(
          id: '2',
          description: 'New complaint: Leaking Tap by John Doe',
          event: 'complaint_created',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        ActivityLog(
          id: '3',
          description: 'Jane Smith assigned to Green Valley Villa',
          event: 'tenant_assigned',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

      _isLoading = false;
      notifyListeners();

      if (repository == null) return;

      // Real API calls would go here
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh specific sections
  Future<void> refreshFinancials() async {
    await loadDashboardData(); // Reload all for now
  }

  Future<void> refreshProperties() async {
    // Trigger PropertyProvider refresh via UI callback or just ignore
  }

  Future<void> refreshActivities() async {
    if (repository == null) return;
    final logsResponse = await repository!.getActivityLogs();
    if (logsResponse.status == Status.success) {
      recentActivities = logsResponse.data ?? [];
      notifyListeners();
    }
  }

  Future<void> refreshAlerts() async {
    // Not implemented yet
  }
}
