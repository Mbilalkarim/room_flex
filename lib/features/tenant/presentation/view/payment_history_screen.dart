import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/features/services/receipt_service.dart';
import 'package:room_flex/features/tenant_management/data/models/tenant_management_models.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';

class PaymentHistoryScreen extends StatelessWidget {
  static String route = "/PaymentHistoryScreen";
  final Tenant tenant;

  const PaymentHistoryScreen({super.key, required this.tenant});

  @override
  Widget build(BuildContext context) {
    // Mock payment history - in real app, fetch from provider/database
    final payments = _getMockPayments();

    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          "Payment History",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: context.colors.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: payments.isEmpty
          ? _buildEmptyState(context)
          : ListView.separated(
              padding: EdgeInsets.all(16.w),
              itemCount: payments.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                return _PaymentCard(payment: payments[index], tenant: tenant);
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80.sp,
            color: context.colors.textSecondary.withValues(alpha: 0.3),
          ),
          SizedBox(height: 16.h),
          Text(
            "No Payment History",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            "Your payment records will appear here",
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colors.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  List<PaymentRecord> _getMockPayments() {
    return [
      PaymentRecord(
        id: '1',
        amount: tenant.rentAmount,
        date: DateTime.now().subtract(Duration(days: 5)),
        method: 'Bank Transfer',
        status: 'Verified',
        receiptNumber: 'RCP-2025-001',
      ),
      PaymentRecord(
        id: '2',
        amount: tenant.rentAmount,
        date: DateTime.now().subtract(Duration(days: 35)),
        method: 'Cash',
        status: 'Verified',
        receiptNumber: 'RCP-2025-002',
      ),
      PaymentRecord(
        id: '3',
        amount: tenant.rentAmount,
        date: DateTime.now().subtract(Duration(days: 65)),
        method: 'UPI',
        status: 'Verified',
        receiptNumber: 'RCP-2024-112',
      ),
      PaymentRecord(
        id: '4',
        amount: tenant.rentAmount,
        date: DateTime.now().subtract(Duration(days: 95)),
        method: 'Bank Transfer',
        status: 'Verified',
        receiptNumber: 'RCP-2024-098',
      ),
    ];
  }
}

class PaymentRecord {
  final String id;
  final double amount;
  final DateTime date;
  final String method;
  final String status;
  final String receiptNumber;

  PaymentRecord({
    required this.id,
    required this.amount,
    required this.date,
    required this.method,
    required this.status,
    required this.receiptNumber,
  });
}

class _PaymentCard extends StatelessWidget {
  final PaymentRecord payment;
  final Tenant tenant;

  const _PaymentCard({required this.payment, required this.tenant});

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM yyyy');

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CurrencyUtils.format(payment.amount),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      dateFormatter.format(payment.date),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  payment.status,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Divider(height: 1, color: context.colors.divider),
          SizedBox(height: 16.h),
          _buildInfoRow(
            context,
            "Payment Method",
            payment.method,
            Icons.payment,
          ),
          SizedBox(height: 8.h),
          _buildInfoRow(
            context,
            "Receipt No.",
            payment.receiptNumber,
            Icons.receipt,
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                try {
                  // Show loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (ctx) => Center(
                      child: Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: context.colors.primaryColor,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              "Generating Receipt...",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  final pdfBytes = await ReceiptService.generateReceipt(
                    tenant: tenant,
                    amountPaid: payment.amount,
                    paymentDate: payment.date,
                    receiptNumber: payment.receiptNumber,
                    paymentMethod: payment.method,
                  );

                  // Close loading
                  Navigator.pop(context);

                  // Show share options
                  showModalBottomSheet(
                    context: context,
                    builder: (ctx) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 12.h),
                          Container(
                            width: 40.w,
                            height: 4.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          ListTile(
                            leading: Icon(
                              Icons.print,
                              color: context.colors.primaryColor,
                            ),
                            title: Text("Print Receipt"),
                            onTap: () async {
                              Navigator.pop(ctx);
                              await ReceiptService.printReceipt(pdfBytes);
                            },
                          ),
                          ListTile(
                            leading: Icon(Icons.share, color: Colors.green),
                            title: Text("Share Receipt"),
                            onTap: () async {
                              Navigator.pop(ctx);
                              await ReceiptService.shareReceipt(
                                pdfBytes: pdfBytes,
                                tenantName: tenant.name,
                                message:
                                    'Rent Receipt #${payment.receiptNumber} - ${tenant.propertyName}',
                              );
                            },
                          ),
                          SizedBox(height: 12.h),
                        ],
                      ),
                    ),
                  );
                } catch (e) {
                  Navigator.pop(context); // Close loading if error
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error generating receipt: $e")),
                  );
                }
              },
              icon: Icon(Icons.download_rounded, color: Colors.white),
              label: Text(
                "Download Receipt",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primaryColor,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: context.colors.textSecondary),
        SizedBox(width: 8.w),
        Text(
          "$label: ",
          style: TextStyle(
            fontSize: 13.sp,
            color: context.colors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            color: context.colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
