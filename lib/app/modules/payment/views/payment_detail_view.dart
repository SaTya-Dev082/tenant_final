// payment_detail_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tenant_new/app/modules/payment/controllers/payment_controller.dart';

class PaymentDetailView extends StatefulWidget {
  final int paymentId;

  const PaymentDetailView({super.key, required this.paymentId});

  @override
  State<PaymentDetailView> createState() => _PaymentDetailViewState();
}

class _PaymentDetailViewState extends State<PaymentDetailView> {
  late final PaymentController paymentController = Get.put(PaymentController());

  String _s(dynamic v) => v == null ? '-' : v.toString();

  @override
  void initState() {
    super.initState();
    paymentController.getPropertyByPayment(widget.paymentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final detail = paymentController.paymentDetail.value;
        if (detail == null) {
          return const Center(child: Text('No detail found'));
        }

        final months = detail['months'] as Map<String, dynamic>?;
        final years = detail['years'] as Map<String, dynamic>?;

        final tenant = detail['tenant'] as Map<String, dynamic>?;
        final room = tenant?['room'] as Map<String, dynamic>?;
        final prop = room?['property'] as Map<String, dynamic>?;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Month: ${_s(months?['name'])}   Year: ${_s(years?['year'])}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text('Amount: ${_s(detail['amount'])}'),
            Text('Payment Date: ${_s(detail['payment_date'])}'),
            const Divider(height: 24),

            const Text('Tenant', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Name: ${_s(tenant?['name'])}'),
            Text('Email: ${_s(tenant?['email'])}'),
            Text('Phone: ${_s(tenant?['phone_number'])}'),
            const Divider(height: 24),

            const Text('Room', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Room Number: ${_s(room?['room_number'])}'),
            Text('Price: ${_s(room?['price'])}'),
            Text('Status: ${_s(room?['status'])}'),
            const Divider(height: 24),

            const Text(
              'Room Properties',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text('Room Rent: ${_s(prop?['room_rent'])}'),
            Text('Water: ${_s(prop?['water'])}'),
            Text('Electricity: ${_s(prop?['electricity'])}'),
            Text('Trash: ${_s(prop?['trash'])}'),
            Text('Parking: ${_s(prop?['parking'])}'),
          ],
        );
      }),
    );
  }
}
