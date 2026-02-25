import 'package:get/get.dart';
import 'package:tenant_new/app/modules/home/controllers/home_controller.dart';
import 'package:tenant_new/app/modules/owner/controllers/owner_controller.dart';

import '../controllers/tenant_controller.dart';

class TenantBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TenantController>(() => TenantController());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<OwnerController>(() => OwnerController());
  }
}
