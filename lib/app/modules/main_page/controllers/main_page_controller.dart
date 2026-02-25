import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class MainPageController extends GetxController {
  //TODO: Implement MainPageController

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  final box = GetStorage();
  // BottomNavigationBar
  var currentIndex = 0;
  void changeBottomIndex({required int index}) {
    currentIndex = index;
    update();
  }
}
