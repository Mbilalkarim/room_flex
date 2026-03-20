import 'package:flutter_test/flutter_test.dart';
import 'package:room_flex/features/auth/data/models/auth_models.dart';
import 'package:room_flex/features/dashboard/data/models/dashboard_models.dart';
import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/features/dashboard/data/models/payment_model.dart';

void main() {
  group('Model Parsing Tests', () {
    test('User.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'name': 'John Doe',
        'email': 'john@example.com',
        'phone': '1234567890',
        'role': 'tenant',
        'profile_image': null,
        'is_active': true,
        'assignments': [
          {'property_id': 101},
        ],
      };

      final user = User.fromJson(json);

      expect(user.id, '1');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
      expect(user.assignedPropertyIds, contains('101'));
    });

    test('Tenant.fromJson handles missing fields', () {
      // JSON simulating backend response where fields are missing
      final json = {
        'id': 'tenant_123',
        'property': {'id': 'prop_1', 'name': 'Sunset Apartments'},
        'unit': {'room_number': '101'},
        'user': {'name': 'Alice', 'phone': '9876543210'},
        'rent_amount': 5000,
        // Missing: id_proof_type, number_of_persons, payment_status
        'occupants': [
          {'name': 'Bob', 'relation': 'Spouse'},
        ],
      };

      final tenant = Tenant.fromJson(json);

      expect(tenant.id, 'tenant_123');
      expect(tenant.propertyName, 'Sunset Apartments');
      expect(tenant.roomName, '101');
      expect(tenant.idProofType, isNull); // Should be null
      expect(
        tenant.numberOfPersons,
        1,
      ); // Should fallback to occupants length (1) -> wait, my logic was occupants.length
      // Let's verify number_of_persons logic:
      // numberOfPersons: json['number_of_persons'] ?? (json['occupants'] as List?)?.length ?? 1,
      // Here occupants length is 1. So it should be 1.

      expect(tenant.paymentStatus, 'Due'); // Default
    });

    test('Property.fromJson handles missing fields', () {
      final json = {
        'id': 'prop_1',
        'name': 'My Property',
        'address': '123 Street, CityName',
        // Missing: city, description, amenities
        'total_floors': 2,
        'total_units': 10,
        'units': [],
      };

      final property = Property.fromJson(json);

      expect(property.id, 'prop_1');
      expect(property.city, 'CityName'); // Inferred from address
      expect(property.description, isNull);
      expect(property.amenities, isEmpty);
    });

    test('DashboardStats.fromJson parses Admin response structure', () {
      final json = {
        'stats': {
          'primary_label': 'Total Revenue',
          'primary_value': 50000.50,
          'secondary_label': 'Managers',
          'secondary_value': 5,
        },
        'chart_data': [
          {'name': 'Jan', 'revenue': 10000, 'tenants': 5},
        ],
      };

      final stats = DashboardStats.fromJson(json);

      expect(stats.primaryLabel, 'Total Revenue');
      expect(stats.primaryValue, 50000.50);
      expect(stats.chartData.length, 1);
      expect(stats.chartData.first.name, 'Jan');
    });

    test('Payment.fromJson parses correctly', () {
      final json = {
        'id': 1,
        'amount': 1500.0,
        'status': 'paid',
        'type': 'rent',
        'is_overdue': false,
        'tenant': {
          'id': 10,
          'user': {'name': 'Tenant Name'},
          'property': {'id': 50, 'name': 'Prop Name'},
        },
      };

      final payment = Payment.fromJson(json);

      expect(payment.id, 1);
      expect(payment.amount, 1500.0);
      expect(payment.tenantName, 'Tenant Name');
      expect(payment.propertyName, 'Prop Name');
    });
  });
}
