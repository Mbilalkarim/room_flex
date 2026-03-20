class Payment {
  final int id;
  final double amount;
  final String status;
  final String type;
  final DateTime? dueDate;
  final DateTime? paymentDate;
  final String? transactionId;
  final String? proofUrl;
  final String? proofStatus;
  final String? remarks;
  final bool isOverdue;
  final String? tenantName;
  final String? propertyName;
  final int? tenantId;
  final String? propertyId;
  final DateTime? createdAt;

  Payment({
    required this.id,
    required this.amount,
    required this.status,
    required this.type,
    this.dueDate,
    this.paymentDate,
    this.transactionId,
    this.proofUrl,
    this.proofStatus,
    this.remarks,
    required this.isOverdue,
    this.tenantName,
    this.propertyName,
    this.tenantId,
    this.propertyId,
    this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    final tenantJson = json['tenant'];
    final userJson = tenantJson != null ? tenantJson['user'] : null;
    final propertyJson = (tenantJson != null && tenantJson['property'] != null)
        ? tenantJson['property']
        : null;

    return Payment(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] ?? 'pending',
      type: json['type'] ?? 'rent',
      dueDate: json['due_date'] != null
          ? DateTime.tryParse(json['due_date'].toString())
          : null,
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'].toString())
          : null,
      transactionId: json['transaction_id'],
      proofUrl: json['proof_url'],
      proofStatus: json['proof_status'],
      remarks: json['remarks'],
      isOverdue: json['is_overdue'] ?? false,
      tenantId: tenantJson != null ? tenantJson['id'] : null,
      tenantName: userJson != null ? userJson['name'] : null,
      propertyName: propertyJson != null ? propertyJson['name'] : null,
      propertyId: propertyJson != null ? propertyJson['id']?.toString() : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'status': status,
      'type': type,
      'due_date': dueDate?.toIso8601String(),
      'payment_date': paymentDate?.toIso8601String(),
      'transaction_id': transactionId,
      'proof_url': proofUrl,
      'proof_status': proofStatus,
      'remarks': remarks,
      'is_overdue': isOverdue,
      'property_id': propertyId,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
