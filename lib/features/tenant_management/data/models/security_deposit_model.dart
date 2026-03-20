/// Model for tracking security deposits and advance payments
class SecurityDeposit {
  final String id;
  final String
  type; // 'Security Deposit', 'Advance Rent', 'Utility Deposit', 'Other'
  final double amount;
  final DateTime paidOn;
  final bool isReturned;
  final DateTime? returnedOn;
  final String? notes;

  SecurityDeposit({
    required this.id,
    required this.type,
    required this.amount,
    required this.paidOn,
    this.isReturned = false,
    this.returnedOn,
    this.notes,
  });

  SecurityDeposit copyWith({
    String? id,
    String? type,
    double? amount,
    DateTime? paidOn,
    bool? isReturned,
    DateTime? returnedOn,
    String? notes,
  }) {
    return SecurityDeposit(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      paidOn: paidOn ?? this.paidOn,
      isReturned: isReturned ?? this.isReturned,
      returnedOn: returnedOn ?? this.returnedOn,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'paid_on': paidOn.toIso8601String(),
      'is_returned': isReturned,
      'returned_on': returnedOn?.toIso8601String(),
      'notes': notes,
    };
  }
}
