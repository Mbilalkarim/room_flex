import 'package:room_flex/features/properties/data/models/properties_models.dart';

/// Provides seed data for testing complex property scenarios.
class PropertyDataSeeder {
  /// Creates a 6-story mixed-use building with shops, halls, and rented rooms.
  static Property getComplexBuilding() {
    return Property(
      id: 'prop-complex-001',
      name: 'Grand Plaza Building',
      address: '123 Main Street',
      city: 'Mumbai',
      pin: '400001',
      contact: '+91 9876543210',
      description: 'A 6-story mixed-use commercial and residential building.',
      category: 'Commercial',
      type: PropertyType.building,
      floors: [
        // Floor 1: Shops
        PropertyFloor(
          floorNumber: 1,
          floorName: 'Ground Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Shop 101',
              beds: [],
              area: 500,
              roomType: RoomType.shop,
              assignedTenantId: 'tenant-shop-001', // Rented
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Shop 102',
              beds: [],
              area: 450,
              roomType: RoomType.shop,
              assignedTenantId: 'tenant-shop-002', // Rented
            ),
            PropertyRoom(
              roomNumber: 3,
              name: 'Shop 103',
              beds: [],
              area: 400,
              roomType: RoomType.shop,
              // Vacant
            ),
          ],
        ),
        // Floor 2: More Shops
        PropertyFloor(
          floorNumber: 2,
          floorName: 'First Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Office 201',
              beds: [],
              area: 800,
              roomType: RoomType.office,
              assignedTenantId: 'tenant-office-001', // Rented
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Shop 202',
              beds: [],
              area: 350,
              roomType: RoomType.shop,
              // Vacant
            ),
          ],
        ),
        // Floor 3: Empty Hall
        PropertyFloor(
          floorNumber: 3,
          floorName: 'Second Floor',
          isEmptyHall: true,
          hallArea: 2500,
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Community Hall',
              beds: [],
              area: 2500,
              roomType: RoomType.hall,
              // Available for events
            ),
          ],
        ),
        // Floor 4: Rooms with beds (skipped floor 4 in name to match user's "5th and 6th")
        PropertyFloor(
          floorNumber: 4,
          floorName: 'Third Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Room 401',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed A',
                  assignedTenantId: 'tenant-bed-001',
                ),
                PropertyBed(
                  bedNumber: 2,
                  name: 'Bed B',
                  assignedTenantId: 'tenant-bed-002',
                ),
                PropertyBed(bedNumber: 3, name: 'Bed C'), // Vacant
              ],
              area: 250,
              roomType: RoomType.bedroom,
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Room 402',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed A',
                  assignedTenantId: 'tenant-bed-003',
                ),
                PropertyBed(
                  bedNumber: 2,
                  name: 'Bed B',
                  assignedTenantId: 'tenant-bed-004',
                ),
              ],
              area: 200,
              roomType: RoomType.bedroom,
              // Fully occupied
            ),
          ],
        ),
        // Floor 5: Mixed occupancy
        PropertyFloor(
          floorNumber: 5,
          floorName: 'Fourth Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Room 501',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed A',
                  assignedTenantId: 'tenant-bed-005',
                ),
                PropertyBed(bedNumber: 2, name: 'Bed B'),
                PropertyBed(bedNumber: 3, name: 'Bed C'),
                PropertyBed(
                  bedNumber: 4,
                  name: 'Bed D',
                  assignedTenantId: 'tenant-bed-006',
                ),
              ],
              area: 300,
              roomType: RoomType.bedroom,
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Room 502',
              beds: [],
              area: 280,
              roomType: RoomType.bedroom,
              assignedTenantId: 'tenant-room-001', // Whole room rented
            ),
          ],
        ),
        // Floor 6: Fully occupied
        PropertyFloor(
          floorNumber: 6,
          floorName: 'Fifth Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Room 601',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed A',
                  assignedTenantId: 'tenant-bed-007',
                ),
                PropertyBed(
                  bedNumber: 2,
                  name: 'Bed B',
                  assignedTenantId: 'tenant-bed-008',
                ),
              ],
              area: 220,
              roomType: RoomType.bedroom,
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Room 602',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed A',
                  assignedTenantId: 'tenant-bed-009',
                ),
                PropertyBed(
                  bedNumber: 2,
                  name: 'Bed B',
                  assignedTenantId: 'tenant-bed-010',
                ),
                PropertyBed(
                  bedNumber: 3,
                  name: 'Bed C',
                  assignedTenantId: 'tenant-bed-011',
                ),
              ],
              area: 260,
              roomType: RoomType.bedroom,
            ),
          ],
        ),
      ],
    );
  }

  /// Creates a second complex building with different layout.
  static Property getComplexBuilding2() {
    return Property(
      id: 'prop-complex-002',
      name: 'Sunrise Towers',
      address: '456 Park Avenue',
      city: 'Delhi',
      pin: '110001',
      contact: '+91 9123456789',
      description: 'A 5-story commercial building with residential units.',
      category: 'Commercial',
      type: PropertyType.building,
      floors: [
        PropertyFloor(
          floorNumber: 1,
          floorName: 'Ground Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Retail Shop A',
              beds: [],
              area: 600,
              roomType: RoomType.shop,
              assignedTenantId: 'tenant-retail-001',
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Retail Shop B',
              beds: [],
              area: 550,
              roomType: RoomType.shop,
            ),
          ],
        ),
        PropertyFloor(
          floorNumber: 2,
          floorName: 'First Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Corporate Office',
              beds: [],
              area: 1200,
              roomType: RoomType.office,
              assignedTenantId: 'tenant-corp-001',
            ),
          ],
        ),
        PropertyFloor(
          floorNumber: 3,
          floorName: 'Second Floor',
          isEmptyHall: true,
          hallArea: 1800,
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Event Hall',
              beds: [],
              area: 1800,
              roomType: RoomType.hall,
            ),
          ],
        ),
        PropertyFloor(
          floorNumber: 4,
          floorName: 'Third Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Dorm 401',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed 1',
                  assignedTenantId: 'tenant-dorm-001',
                ),
                PropertyBed(bedNumber: 2, name: 'Bed 2'),
                PropertyBed(
                  bedNumber: 3,
                  name: 'Bed 3',
                  assignedTenantId: 'tenant-dorm-002',
                ),
                PropertyBed(bedNumber: 4, name: 'Bed 4'),
              ],
              area: 350,
              roomType: RoomType.bedroom,
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Dorm 402',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed 1',
                  assignedTenantId: 'tenant-dorm-003',
                ),
                PropertyBed(
                  bedNumber: 2,
                  name: 'Bed 2',
                  assignedTenantId: 'tenant-dorm-004',
                ),
              ],
              area: 280,
              roomType: RoomType.bedroom,
            ),
          ],
        ),
        PropertyFloor(
          floorNumber: 5,
          floorName: 'Fourth Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Suite 501',
              beds: [],
              area: 400,
              roomType: RoomType.bedroom,
              assignedTenantId: 'tenant-suite-001', // Whole room
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Suite 502',
              beds: [],
              area: 420,
              roomType: RoomType.bedroom,
              assignedTenantId: 'tenant-suite-002',
            ),
          ],
        ),
      ],
    );
  }

  /// Creates a single-family house with family members living in it.
  static Property getFamilyHouse() {
    return Property(
      id: 'prop-house-001',
      name: 'Kumar Residence',
      address: '789 Green Lane',
      city: 'Bangalore',
      pin: '560001',
      contact: '+91 9988776655',
      description: 'A family home with 3 bedrooms.',
      category: 'Residential',
      type: PropertyType.house,
      floors: [
        PropertyFloor(
          floorNumber: 0,
          floorName: 'Ground Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Living Room',
              beds: [],
              area: 400,
              roomType: RoomType.hall,
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Kitchen',
              beds: [],
              area: 150,
              roomType: RoomType.kitchen,
            ),
            PropertyRoom(
              roomNumber: 3,
              name: 'Master Bedroom',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Main Bed',
                  assignedTenantId: 'family-member-001',
                ),
              ],
              area: 250,
              roomType: RoomType.bedroom,
            ),
          ],
        ),
        PropertyFloor(
          floorNumber: 1,
          floorName: 'First Floor',
          rooms: [
            PropertyRoom(
              roomNumber: 1,
              name: 'Bedroom 2',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed',
                  assignedTenantId: 'family-member-002',
                ),
              ],
              area: 200,
              roomType: RoomType.bedroom,
            ),
            PropertyRoom(
              roomNumber: 2,
              name: 'Bedroom 3',
              beds: [
                PropertyBed(
                  bedNumber: 1,
                  name: 'Bed',
                  assignedTenantId: 'family-member-003',
                ),
              ],
              area: 180,
              roomType: RoomType.bedroom,
            ),
            PropertyRoom(
              roomNumber: 3,
              name: 'Study Room',
              beds: [],
              area: 120,
              roomType: RoomType.office,
            ),
          ],
        ),
      ],
    );
  }

  /// Returns all seed properties.
  static List<Property> getAllSeedProperties() {
    return [getComplexBuilding(), getComplexBuilding2(), getFamilyHouse()];
  }
}
