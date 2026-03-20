// import 'package:flutter_stripe/flutter_stripe.dart';
//
// class StripeService {
//   /// Create Payment Method directly from CardField input
//   /// No Payment Intent or Client Secret needed at this stage
//   static Future<String?> createPaymentMethodFromCard({
//     required String name,
//     required String email,
//     String? phone,
//   }) async {
//     try {
//       print('\n🚀 Creating payment method...');
//       print('Name: $name');
//       print('Email: $email');
//
//       // Create PaymentMethod using CardField data
//       final paymentMethod = await Stripe.instance.createPaymentMethod(
//         params: PaymentMethodParams.card(
//           paymentMethodData: PaymentMethodData(
//             billingDetails: BillingDetails(
//               name: name,
//               email: email,
//               phone: phone,
//             ),
//           ),
//         ),
//       );
//
//       print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//       print('✅ PAYMENT METHOD CREATED');
//       print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//       print('Payment Method ID: ${paymentMethod.id}');
//       print('Card Brand: ${paymentMethod.card?.brand}');
//       print('Last 4: ${paymentMethod.card?.last4}');
//       print(
//         'Exp: ${paymentMethod.card?.expMonth}/${paymentMethod.card?.expYear}',
//       );
//       print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
//
//       return paymentMethod.id; // Returns pm_...
//     } catch (e) {
//       print('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//       print('❌ FAILED TO CREATE PAYMENT METHOD');
//       print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//       print('Error: $e');
//       print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
//       rethrow;
//     }
//   }
// }
