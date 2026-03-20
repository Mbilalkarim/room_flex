class MockData {
  // Store the role statically to simulate a session across app reloads/profile checks
  static String currentUserRole = 'admin';

  static Map<String, dynamic> get loginSuccess => {
    'success': true,
    'message': 'Login successful (Mock - $currentUserRole)',
    'data': {
      'user': {
        'id': currentUserRole == 'tenant'
            ? 2
            : currentUserRole == 'manager'
            ? 3
            : 1,
        'name': 'Demo $currentUserRole',
        'email': '$currentUserRole@demo.com',
        'phone': '+1234567890',
        'role': currentUserRole,
      },
      'token': 'mock_jwt_token_12345',
    },
  };

  static Map<String, dynamic> get profileSuccess => {
    'success': true,
    'message': 'Profile fetched (Mock)',
    'data': {
      'id': currentUserRole == 'tenant'
          ? 2
          : currentUserRole == 'manager'
          ? 3
          : 1,
      'name': 'Demo $currentUserRole',
      'email': '$currentUserRole@demo.com',
      'phone': '+1234567890',
      'role': currentUserRole,
    },
  };

  static const Map<String, dynamic> adminDashboardStats = {
    'success': true,
    'message': 'Stats fetched (Mock)',
    'data': {
      'total_properties': 12,
      'total_units': 150,
      'occupied_units': 130,
      'vacant_units': 20,
      'total_tenants': 145,
      'active_complaints': 5,
      'pending_maintenance': 3,
      'monthly_revenue': 45000,
      'monthly_expenses': 5000,
    },
  };

  static const Map<String, dynamic> announcementsList = {
    'success': true,
    'message': 'Announcements fetched (Mock)',
    'data': [
      {
        'id': "1",
        'title': 'Welcome to Room Flex',
        'content':
            'This is a mock announcement showing that dummy data is working.',
        'created_at': '2026-01-01T10:00:00Z',
      },
      {
        'id': "2",
        'title': 'System Maintenance',
        'content': 'We will have a scheduled maintenance on Saturday at 2 AM.',
        'created_at': '2026-02-15T15:30:00Z',
      },
    ],
  };

  static const Map<String, dynamic> propertiesList = {
    'success': true,
    'message': 'Properties fetched (Mock)',
    'data': {
      'items': [
        {
          'id': 'prop-1',
          'name': 'Sunset Apartments',
          'address': '123 Main St',
          'city': 'New York',
          'property_type': 'building',
          'total_floors': 3,
          'total_units': 15,
          'occupancy_rate': 85.5,
          'image_url':
              'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=500',
          'description': 'A beautiful apartment complex',
          'amenities': ['WiFi', 'Parking', 'Gym'],
          'units': [
            {
              'id': 'unit-1',
              'type': 'room',
              'floor': 1,
              'unit_number': '101',
              'rent_amount': 1500.0,
            },
            {
              'id': 'unit-2',
              'type': 'room',
              'floor': 1,
              'unit_number': '102',
              'rent_amount': 1200.0,
            },
          ],
        },
        {
          'id': 'prop-2',
          'name': 'Green Valley Villa',
          'address': '456 Oak Rd',
          'city': 'San Francisco',
          'property_type': 'house',
          'total_floors': 2,
          'total_units': 4,
          'occupancy_rate': 100.0,
          'image_url':
              'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=500',
          'description': 'Spacious villa with garden',
          'amenities': ['Garden', 'Pool', 'Security'],
          'units': [
            {
              'id': 'unit-3',
              'type': 'room',
              'floor': 1,
              'unit_number': 'Master Bedroom',
              'rent_amount': 2500.0,
            },
          ],
        },
      ],
    },
  };

  static const Map<String, dynamic> tenantsList = {
    'success': true,
    'message': 'Tenants fetched (Mock)',
    'data': {
      'items': [
        {
          'id': 1,
          'property': {
            'id': 'prop-1',
            'name': 'Sunset Apartments',
            'floor_name': 'Floor 1',
          },
          'unit': {'room_number': '101'},
          'user': {
            'name': 'John Doe',
            'phone': '+1234567890',
            'email': 'john@example.com',
            'profile_image': 'https://i.pravatar.cc/150?u=a042581f4e29026704d',
          },
          'status': 'Active',
          'payment_status': 'Paid',
          'rent_amount': 1500.0,
          'security_deposit': 3000.0,
          'contract_start': '2025-01-01T00:00:00Z',
          'contract_end': '2026-01-01T00:00:00Z',
        },
        {
          'id': 2,
          'property': {
            'id': 'prop-2',
            'name': 'Green Valley Villa',
            'floor_name': 'Floor 1',
          },
          'room_number': 'Master Bedroom',
          'user': {
            'name': 'Jane Smith',
            'phone': '+0987654321',
            'email': 'jane@example.com',
            'profile_image': 'https://i.pravatar.cc/150?u=a042581f4e29026704e',
          },
          'status': 'Notice Period',
          'payment_status': 'Due',
          'rent_amount': 2500.0,
          'security_deposit': 5000.0,
          'contract_start': '2024-06-01T00:00:00Z',
          'contract_end': '2025-06-01T00:00:00Z',
        },
      ],
    },
  };

  static const Map<String, dynamic> paymentsList = {
    'success': true,
    'message': 'Payments fetched (Mock)',
    'data': {
      'items': [
        {
          'id': 101,
          'amount': 1500.0,
          'status': 'completed',
          'type': 'rent',
          'due_date': '2026-03-01T00:00:00Z',
          'payment_date': '2026-03-02T10:00:00Z',
          'transaction_id': 'TXN123456',
          'is_overdue': false,
          'tenant': {
            'id': 1,
            'user': {'name': 'John Doe'},
            'property': {'id': 'prop-1', 'name': 'Sunset Apartments'},
          },
          'created_at': '2026-03-02T10:00:00Z',
        },
        {
          'id': 102,
          'amount': 2500.0,
          'status': 'pending',
          'type': 'rent',
          'due_date': '2026-03-01T00:00:00Z',
          'is_overdue': true,
          'tenant': {
            'id': 2,
            'user': {'name': 'Jane Smith'},
            'property': {'id': 'prop-2', 'name': 'Green Valley Villa'},
          },
          'created_at': '2026-02-28T10:00:00Z',
        },
      ],
    },
  };

  static const Map<String, dynamic> complaintsList = {
    'success': true,
    'message': 'Complaints fetched (Mock)',
    'data': {
      'items': [
        {
          'id': 201,
          'title': 'Leaking Tap in Kitchen',
          'description': 'The kitchen tap is leaking since yesterday.',
          'category': 'plumbing',
          'status': 'pending',
          'image_urls': [],
          'created_at': '2026-03-05T08:30:00Z',
          'tenant': {
            'user': {'name': 'John Doe'},
          },
          'property': {'name': 'Sunset Apartments'},
        },
        {
          'id': 202,
          'title': 'AC not cooling',
          'description': 'The AC in the living room is blowing warm air.',
          'category': 'electrical',
          'status': 'resolved',
          'image_urls': [],
          'resolved_at': '2026-03-01T15:00:00Z',
          'created_at': '2026-02-28T09:00:00Z',
          'tenant': {
            'user': {'name': 'Jane Smith'},
          },
          'property': {'name': 'Green Valley Villa'},
          'assignee': {'name': 'Mike (Technician)'},
        },
      ],
    },
  };

  static const Map<String, dynamic> maintenanceList = {
    'success': true,
    'message': 'Maintenance fetched (Mock)',
    'data': {
      'items': [
        {
          'id': 301,
          'property_id': 'prop-1',
          'title': 'Monthly Elevator Check',
          'description': 'Routine maintenance for both elevators.',
          'priority': 'medium',
          'status': 'scheduled',
          'scheduled_date': '2026-03-15T10:00:00Z',
          'cost': 150.0,
          'created_at': '2026-03-01T09:00:00Z',
        },
        {
          'id': 302,
          'property_id': 'prop-2',
          'title': 'Pool Cleaning',
          'description': 'Deep cleaning and chemical balancing of the pool.',
          'priority': 'low',
          'status': 'completed',
          'cost': 80.0,
          'created_at': '2026-02-20T10:00:00Z',
        },
      ],
    },
  };

  static const Map<String, dynamic> notificationsList = {
    'success': true,
    'message': 'Notifications fetched (Mock)',
    'data': {
      'items': [
        {
          'id': 1, // ID usually int
          'data': {
            'title': 'Rent Due Reminder',
            'message': 'Your rent for March is due tomorrow.',
            'type': 'warning',
          },
          'created_at': '2026-03-05T12:00:00Z',
          'read_at': null,
        },
        {
          'id': 2,
          'data': {
            'title': 'Complaint Resolved',
            'message': 'Your AC complaint has been marked as resolved.',
            'type': 'success',
          },
          'created_at': '2026-03-01T16:00:00Z',
          'read_at': '2026-03-01T16:30:00Z',
        },
      ],
    },
  };

  static const Map<String, dynamic> arrayListSuccess = {
    'success': true,
    'message': 'List fetched (Mock)',
    'data': {'items': []},
  };

  static const Map<String, dynamic> objectSuccess = {
    'success': true,
    'message': 'Operation successful (Mock)',
    'data': {},
  };

  static dynamic getMockResponse(String path, String method, [dynamic data]) {
    final methodUp = method.toUpperCase();

    if (path.contains('/auth/login')) {
      if (data is Map<String, dynamic>) {
        final identifier = (data['identifier'] ?? data['email'] ?? '')
            .toString()
            .toLowerCase();
        if (identifier.contains('tenant')) {
          currentUserRole = 'tenant';
        } else if (identifier.contains('manager')) {
          currentUserRole = 'manager';
        } else if (identifier.contains('owner')) {
          currentUserRole = 'owner';
        } else {
          currentUserRole = 'admin';
        }
      }
      return loginSuccess;
    }

    if (path.contains('/profile')) return profileSuccess;
    if (path.contains('/dashboard/stats')) return adminDashboardStats;

    // Helper for List vs Single CRUD
    dynamic handleCrud(String entityPath, Map<String, dynamic> mockList) {
      if (path.endsWith(entityPath)) {
        if (methodUp == 'GET') return mockList;
        // POST returns the first item to simulate creation
        final items = mockList['data']['items'] as List?;
        if (items != null && items.isNotEmpty) {
          return {
            'success': true,
            'message': 'Success (Mock)',
            'data': items.first,
          };
        }
        return {'success': true, 'message': 'Success (Mock)', 'data': {}};
      } else if (path.contains('$entityPath/')) {
        // detail endpoint like /properties/1
        if (methodUp == 'GET' || methodUp == 'PUT' || methodUp == 'PATCH') {
          final items = mockList['data']['items'] as List?;
          if (items != null && items.isNotEmpty) {
            return {
              'success': true,
              'message': 'Success (Mock)',
              'data': items.first,
            };
          }
          return {'success': true, 'message': 'Success (Mock)', 'data': {}};
        }
        if (methodUp == 'DELETE') return objectSuccess;
      }
      return null;
    }

    final propertiesRes = handleCrud('/properties', propertiesList);
    if (propertiesRes != null) return propertiesRes;

    final tenantsRes = handleCrud('/tenants', tenantsList);
    if (tenantsRes != null) return tenantsRes;

    final paymentsRes = handleCrud('/payments', paymentsList);
    if (paymentsRes != null) return paymentsRes;

    final complaintsRes = handleCrud('/complaints', complaintsList);
    if (complaintsRes != null) return complaintsRes;

    final maintenanceRes = handleCrud('/maintenance', maintenanceList);
    if (maintenanceRes != null) return maintenanceRes;

    final notificationsRes = handleCrud('/notifications', notificationsList);
    if (notificationsRes != null) return notificationsRes;

    final announcementsRes = handleCrud('/announcements', announcementsList);
    if (announcementsRes != null) return announcementsRes;

    if (methodUp == 'GET') {
      if (path.endsWith('/units') || path.endsWith('/activity-logs')) {
        return arrayListSuccess;
      }
    }

    // Default fallback to an object structure
    return objectSuccess;
  }
}
