import 'package:flutter/material.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/properties_models.dart';
import '../../data/models/property_unit_model.dart';
import '../../domain/repository/properties_repository.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertiesRepository? repository;

  PropertyProvider({this.repository});

  List<Property> _properties = [];
  List<Property> get properties => _properties;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  bool _hasMore = true;

  // ─────────────── Properties ───────────────

  Future<void> fetchProperties({bool refresh = false, String? search}) async {
    if (refresh) {
      _properties = [];
      _hasMore = true;
      notifyListeners();
    }

    if (!_hasMore && !refresh) return;
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // OVERRIDE FOR DUMMY DATA AS REQUESTED BY USER
      _properties = [
        Property(
          id: 'prop-1',
          name: 'Sunset Apartments',
          address: '123 Main St',
          city: 'New York',
          type: PropertyType.building,
          totalFloors: 3,
          totalUnits: 15,
          occupancyRate: 85.5,
          images: [
            'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=500',
          ],
          description: 'A beautiful apartment complex',
          amenities: ['WiFi', 'Parking', 'Gym'],
          floors: [
            PropertyFloor(
              floorNumber: 1,
              floorName: 'Floor 1',
              rooms: [
                PropertyRoom(
                  roomNumber: 101,
                  name: '101',
                  beds: [],
                  roomType: RoomType.bedroom,
                  assignedTenantId: 't-1',
                ),
                PropertyRoom(
                  roomNumber: 102,
                  name: '102',
                  beds: [],
                  roomType: RoomType.bedroom,
                  assignedTenantId: 't-3',
                ),
              ],
            ),
          ],
        ),
        Property(
          id: 'prop-2',
          name: 'Green Valley Villa',
          address: '456 Oak Rd',
          city: 'San Francisco',
          type: PropertyType.house,
          totalFloors: 2,
          totalUnits: 4,
          occupancyRate: 100.0,
          images: [
            'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=500',
          ],
          description: 'Spacious villa with garden',
          amenities: ['Garden', 'Pool', 'Security'],
          floors: [
            PropertyFloor(
              floorNumber: 1,
              floorName: 'Ground Floor',
              rooms: [
                PropertyRoom(
                  roomNumber: 1,
                  name: 'Master Bedroom',
                  beds: [],
                  roomType: RoomType.bedroom,
                  assignedTenantId: 't-2',
                ),
              ],
            ),
          ],
        ),
        Property(
          id: 'prop-3',
          name: 'Oceanview Heights',
          address: '789 Beach Blvd',
          city: 'Miami',
          type: PropertyType.building,
          totalFloors: 5,
          totalUnits: 20,
          occupancyRate: 60.0,
          images: [
            'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=500',
          ],
          description: 'Luxury oceanfront living',
          amenities: ['WiFi', 'Pool', 'Gym', 'Beach Access'],
          floors: [
            PropertyFloor(
              floorNumber: 1,
              floorName: 'Floor 1',
              rooms: [
                PropertyRoom(
                  roomNumber: 101,
                  name: '101',
                  beds: [],
                  roomType: RoomType.bedroom,
                ),
              ],
            ),
          ],
        ),
      ];
      _hasMore = false;

      if (repository == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Real API call would go here if we weren't overriding
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<Property>> addProperty(Map<String, dynamic> data) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.addProperty(data);
      if (response.status == Status.success && response.data != null) {
        _properties.insert(0, response.data!);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<Property>> updateProperty(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.updateProperty(id, data);
      if (response.status == Status.success && response.data != null) {
        final index = _properties.indexWhere((p) => p.id == id);
        if (index != -1) {
          _properties[index] = response.data!;
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> deleteProperty(String id) async {
    if (repository == null) {
      return ApiResponse(
        status: Status.error,
        message: "Repository not initialized",
      );
    }
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.deleteProperty(id);
      if (response.status == Status.success) {
        _properties.removeWhere((p) => p.id == id);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────── Units ───────────────

  // Cache units by propertyId if needed, or just fetch on demand
  List<PropertyUnit> _currentUnits = [];
  List<PropertyUnit> get currentUnits => _currentUnits;

  Future<void> fetchUnits(String propertyId) async {
    if (repository == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.getUnits(propertyId);
      if (response.status == Status.success) {
        _currentUnits = response.data ?? [];
      }
    } catch (e) {
      debugPrint("Error fetching units: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<PropertyUnit>> addUnit(Map<String, dynamic> data) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.addUnit(data);
      if (response.status == Status.success && response.data != null) {
        _currentUnits.add(response.data!);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<PropertyUnit>> updateUnit(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.updateUnit(id, data);
      if (response.status == Status.success && response.data != null) {
        final index = _currentUnits.indexWhere((u) => u.id == id);
        if (index != -1) {
          _currentUnits[index] = response.data!;
          notifyListeners();
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> deleteUnit(String id) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.deleteUnit(id);
      if (response.status == Status.success) {
        _currentUnits.removeWhere((u) => u.id == id);
        notifyListeners();
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> updateUnitStatus(String id, String status) async {
    if (repository == null)
      return ApiResponse(status: Status.error, message: "No repo");

    _isLoading = true;
    notifyListeners();
    try {
      final response = await repository!.updateUnitStatus(id, status);
      if (response.status == Status.success) {
        final index = _currentUnits.indexWhere((u) => u.id == id);
        if (index != -1) {
          String pid = _currentUnits[index].propertyId;
          // Refresh list for property
          await fetchUnits(pid);
        }
      }
      return response;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper for UI statistics (Legacy support)
  int getoccupiedUnitsCount(String propertyId) {
    // This depends on the API populating floors/units correctly in Property model.
    // Ensure Property.fromJson handles the hierarchy.
    final pIndex = _properties.indexWhere((p) => p.id == propertyId);
    if (pIndex == -1) return 0;

    final p = _properties[pIndex];
    int count = 0;
    for (var f in p.floors) {
      for (var r in f.rooms) {
        // Check beds occupation
        count += r.beds.where((b) => b.assignedTenantId != null).length;
        // Check room occupation
        if (r.assignedTenantId != null) count += 1; // Assuming room is 1 unit
      }
    }
    return count;
  }

  void vacateBedByTenantId(String tenantId) {
    // Ideally call API then refresh.
    // For legacy UI support, assume parent triggered API call elsewhere (TenantProvider)
    // Here we just refresh everything.
    fetchProperties(refresh: true);
  }

  void occupyBed(
    String propertyId,
    String floorName,
    String roomName,
    String bedName,
    String tenantId,
  ) {
    // Just refresh.
    fetchProperties(refresh: true);
  }
}
