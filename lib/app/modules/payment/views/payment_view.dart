import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tenant_new/app/modules/payment/controllers/payment_controller.dart';
import 'package:tenant_new/app/modules/payment/views/payment_detail_view.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({super.key, required this.tenantId});
  final String tenantId;

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  late final PaymentController paymentController;
  late final String controllerTag;

  @override
  void initState() {
    super.initState();
    controllerTag = "pay_${widget.tenantId}";
    paymentController = Get.put(PaymentController(), tag: controllerTag);
    paymentController.getPaymentsByTenant(tenantId: widget.tenantId);
  }

  @override
  void dispose() {
    Get.delete<PaymentController>(tag: controllerTag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = paymentController.payments;

      if (list.isEmpty) return const Center(child: Text("No Payment"));

      return RefreshIndicator(
        onRefresh: () =>
            paymentController.getPaymentsByTenant(tenantId: widget.tenantId),
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final p = list[i];
            return ListTile(
              onTap: () {
                final id = p.id;
                if (id == null) return;

                // Pass the same controller tag so PaymentDetailView reads the same controller instance.
                Get.to(() => PaymentDetailView(paymentId: p.id!));
              },
              title: Text(
                "Month: ${p.monthName ?? '-'}  Year: ${p.yearName ?? '-'}",
              ),
              subtitle: Text("Amount: ${p.amount ?? ''}"),
            );
          },
        ),
      );
    });
  }
}
