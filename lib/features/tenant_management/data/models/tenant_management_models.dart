import 'security_deposit_model.dart';

/// Utility billing type
enum UtilityBillingType {
  free, // Included in rent
  fixed, // Fixed monthly amount
  metered, // Based on meter reading
}

/// Utility included in the rental
class RentalUtility {
  final String name; // e.g., "Electricity", "Water", "WiFi"
  final UtilityBillingType billingType;
  final double? fixedAmount; // For fixed billing
  final double? meterRate; // Per unit rate for metered
  final String? meterUnit; // e.g., "kWh", "gallons"

  RentalUtility({
    required this.name,
    required this.billingType,
    this.fixedAmount,
    this.meterRate,
    this.meterUnit,
  });

  factory RentalUtility.fromJson(Map<String, dynamic> json) {
    return RentalUtility(
      name: json['name'] ?? '',
      billingType: _parseBillingType(json['billing_type']),
      fixedAmount: (json['fixed_amount'] as num?)?.toDouble(),
      meterRate: (json['meter_rate'] as num?)?.toDouble(),
      meterUnit: json['meter_unit'],
    );
  }

  static UtilityBillingType _parseBillingType(String? type) {
    switch (type) {
      case 'fixed':
        return UtilityBillingType.fixed;
      case 'metered':
        return UtilityBillingType.metered;
      default:
        return UtilityBillingType.free;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'billing_type': billingType.name,
      'fixed_amount': fixedAmount,
      'meter_rate': meterRate,
      'meter_unit': meterUnit,
    };
  }
}

/// Rental agreement details
class RentalAgreement {
  final String? agreementNumber;
  final DateTime? signedOn;
  final int leaseDurationMonths;
  final double? annualIncrement; // Rent increase percentage
  final int lockInPeriodMonths;
  final String? agreementDocUrl;
  final List<String> termsAndConditions;

  RentalAgreement({
    this.agreementNumber,
    this.signedOn,
    this.leaseDurationMonths = 11,
    this.annualIncrement,
    this.lockInPeriodMonths = 3,
    this.agreementDocUrl,
    this.termsAndConditions = const [],
  });

  factory RentalAgreement.fromJson(Map<String, dynamic> json) {
    return RentalAgreement(
      agreementNumber: json['agreement_number'],
      signedOn: json['signed_on'] != null
          ? DateTime.tryParse(json['signed_on'])
          : null,
      leaseDurationMonths: json['lease_duration_months'] ?? 11,
      annualIncrement: (json['annual_increment'] as num?)?.toDouble(),
      lockInPeriodMonths: json['lock_in_period_months'] ?? 3,
      agreementDocUrl: json['agreement_doc_url'],
      termsAndConditions: json['terms_and_conditions'] != null
          ? List<String>.from(json['terms_and_conditions'])
          : [],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'agreement_number': agreementNumber,
      'signed_on': signedOn?.toIso8601String(),
      'lease_duration_months': leaseDurationMonths,
      'annual_increment': annualIncrement,
      'lock_in_period_months': lockInPeriodMonths,
      'agreement_doc_url': agreementDocUrl,
      'terms_and_conditions': termsAndConditions,
    };
  }
}

class Tenant {
  final String id;
  final String propertyId;
  final String propertyName;
  final String? floorName;
  final String? roomName;
  final String? bedName;

  final String name;
  final String phone;
  final String? email;
  final String? idProofType; // e.g., "Aadhar", "PAN", "Passport"
  final String? idProofNumber;
  final int numberOfPersons;

  final double rentAmount;
  final double securityDeposit;
  final double paidAmount;
  final DateTime startDate;
  final DateTime? endDate;

  // Notice Period
  final int noticePeriodDays;
  final DateTime? noticeGivenOn;

  // Multiple Security Deposits
  final List<SecurityDeposit> deposits;

  final String status;
  final String paymentStatus;
  final String? paymentProofUrl;
  final String? image;

  final List<String> documents;
  final List<EmergencyContact> emergencyContacts;

  // NEW: Agreement & Utilities
  final RentalAgreement? agreement;
  final List<RentalUtility> utilities;
  final List<dynamic>? fixedBills;
  final List<dynamic>? occupants;

  // Checkout checklist
  final bool rentCleared;
  final bool depositsReturned;
  final bool roomInspected;

  Tenant({
    required this.id,
    required this.propertyId,
    required this.propertyName,
    this.floorName,
    this.roomName,
    this.bedName,
    required this.name,
    required this.phone,
    this.email,
    this.idProofType,
    this.idProofNumber,
    this.numberOfPersons = 1,
    required this.rentAmount,
    required this.securityDeposit,
    this.paidAmount = 0,
    required this.startDate,
    this.endDate,
    this.noticePeriodDays = 30,
    this.noticeGivenOn,
    this.deposits = const [],
    this.status = 'Active',
    this.paymentStatus = 'Due',
    this.paymentProofUrl,
    this.image,
    this.documents = const [],
    this.emergencyContacts = const [],
    this.agreement,
    this.utilities = const [],
    this.fixedBills,
    this.occupants,
    this.rentCleared = false,
    this.depositsReturned = false,
    this.roomInspected = false,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id']?.toString() ?? '',
      propertyId: json['property']?['id']?.toString() ?? '',
      propertyName: json['property']?['name'] ?? 'Unknown Property',
      floorName: json['property']?['floor_name'], // Assuming relation
      roomName: json['unit']?['room_number'] ?? json['room_number'],
      bedName: json['bed_name'],
      name: json['user']?['name'] ?? 'Unknown',
      phone: json['user']?['phone'] ?? '',
      email: json['user']?['email'],
      idProofType: json['id_proof_type'], // Backend: missing, allows null
      idProofNumber: json['id_proof_number'],
      numberOfPersons:
          json['number_of_persons'] ??
          (json['occupants'] as List?)?.length ??
          1, // Fallback to occupants count
      rentAmount: (json['rent_amount'] as num?)?.toDouble() ?? 0.0,
      securityDeposit: (json['security_deposit'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      startDate: json['contract_start'] != null
          ? (DateTime.tryParse(json['contract_start'].toString()) ??
                DateTime.now())
          : DateTime.now(),
      endDate: json['contract_end'] != null
          ? DateTime.tryParse(json['contract_end'].toString())
          : null,
      status: json['status'] ?? 'Active',
      paymentStatus:
          json['payment_status'] ?? 'Due', // Backend: missing, defaults to Due
      image: json['user']?['profile_image'],
      utilities: json['utilities'] != null
          ? (json['utilities'] as List)
                .map((e) => RentalUtility.fromJson(e))
                .toList()
          : [],
      emergencyContacts: json['emergency_contacts'] != null
          ? (json['emergency_contacts'] as List)
                .map((e) => EmergencyContact.fromJson(e))
                .toList()
          : [],
      agreement: json['agreement_details'] != null
          ? RentalAgreement.fromJson(json['agreement_details'])
          : null,
      fixedBills: json['fixed_bills'],
      occupants: json['occupants'],
      documents: json['documents'] != null
          ? List<String>.from(json['documents'])
          : [],
    );
  }

  Tenant copyWith({
    String? id,
    String? propertyId,
    String? propertyName,
    String? floorName,
    String? roomName,
    String? bedName,
    String? name,
    String? phone,
    String? email,
    String? idProofType,
    String? idProofNumber,
    int? numberOfPersons,
    double? rentAmount,
    double? securityDeposit,
    double? paidAmount,
    DateTime? startDate,
    DateTime? endDate,
    int? noticePeriodDays,
    DateTime? noticeGivenOn,
    List<SecurityDeposit>? deposits,
    String? status,
    String? paymentStatus,
    String? paymentProofUrl,
    String? image,
    List<String>? documents,
    List<EmergencyContact>? emergencyContacts,
    RentalAgreement? agreement,
    List<RentalUtility>? utilities,
    bool? rentCleared,
    bool? depositsReturned,
    bool? roomInspected,
  }) {
    return Tenant(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      propertyName: propertyName ?? this.propertyName,
      floorName: floorName ?? this.floorName,
      roomName: roomName ?? this.roomName,
      bedName: bedName ?? this.bedName,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      idProofType: idProofType ?? this.idProofType,
      idProofNumber: idProofNumber ?? this.idProofNumber,
      numberOfPersons: numberOfPersons ?? this.numberOfPersons,
      rentAmount: rentAmount ?? this.rentAmount,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      paidAmount: paidAmount ?? this.paidAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      noticePeriodDays: noticePeriodDays ?? this.noticePeriodDays,
      noticeGivenOn: noticeGivenOn ?? this.noticeGivenOn,
      deposits: deposits ?? this.deposits,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentProofUrl: paymentProofUrl ?? this.paymentProofUrl,
      image: image ?? this.image,
      documents: documents ?? this.documents,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      agreement: agreement ?? this.agreement,
      utilities: utilities ?? this.utilities,
      rentCleared: rentCleared ?? this.rentCleared,
      depositsReturned: depositsReturned ?? this.depositsReturned,
      roomInspected: roomInspected ?? this.roomInspected,
    );
  }

  DateTime? get noticeEndDate {
    if (noticeGivenOn == null) return null;
    return noticeGivenOn!.add(Duration(days: noticePeriodDays));
  }

  int get noticeDaysRemaining {
    if (noticeEndDate == null) return 0;
    final remaining = noticeEndDate!.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  double get totalDeposits {
    return deposits.fold(0.0, (sum, d) => sum + d.amount);
  }

  double get unreturnedDeposits {
    return deposits
        .where((d) => !d.isReturned)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'property_id': propertyId,
      'unit_id': null, // Logic might need adjustment but matching fields
      'room_number': roomName,
      'bed_name': bedName,
      'name': name,
      'phone': phone,
      'email': email,
      'id_proof_type': idProofType,
      'id_proof_number': idProofNumber,
      'number_of_persons': numberOfPersons,
      'rent_amount': rentAmount,
      'security_deposit': securityDeposit,
      'paid_amount': paidAmount,
      'contract_start': startDate.toIso8601String(),
      'contract_end': endDate?.toIso8601String(),
      'status': status,
      'payment_status': paymentStatus,
      'payment_proof_url': paymentProofUrl,
      'utilities': utilities.map((e) => e.toJson()).toList(),
      'emergency_contacts': emergencyContacts.map((e) => e.toJson()).toList(),
      'agreement_details': agreement?.toJson(),
      'fixed_bills': fixedBills,
      'occupants': occupants,
      'documents': documents,
    };
  }
}

class EmergencyContact {
  final String name;
  final String relation;
  final String number;

  EmergencyContact({
    required this.name,
    required this.relation,
    required this.number,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'] ?? '',
      relation: json['relation'] ?? '',
      number: json['number'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'name': name, 'relation': relation, 'number': number};
  }
}
