import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/owner_controller.dart';

class OwnerView extends GetView<OwnerController> {
  const OwnerView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OwnerView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'OwnerView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
