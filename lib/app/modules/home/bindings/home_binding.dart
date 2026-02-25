import 'package:get/get.dart';
import 'package:tenant_new/app/modules/owner/controllers/owner_controller.dart';

import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
