import 'package:get/get.dart';

import '../modules/authentication/bindings/authentication_binding.dart';
import '../modules/authentication/views/sign_up_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/main_page/bindings/main_page_binding.dart';
import '../modules/main_page/views/main_page_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/owner/bindings/owner_binding.dart';
import '../modules/owner/views/owner_view.dart';
import '../modules/payment/bindings/payment_binding.dart';
import '../modules/payment/views/payment_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/room/bindings/room_binding.dart';
import '../modules/room/views/room_view.dart';
import '../modules/tenant/bindings/tenant_binding.dart';
import '../modules/tenant/views/tenant_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.MAIN_PAGE;
  static const INITIALAUTH = Routes.AUTHENTICATION;

  static final routes = [
    GetPage(name: _Paths.HOME, page: () => HomeView(), binding: HomeBinding()),
    GetPage(
      name: _Paths.MAIN_PAGE,
      page: () => MainPageView(),
      binding: MainPageBinding(),
    ),
    GetPage(
      name: _Paths.OWNER,
      page: () => OwnerView(),
      binding: OwnerBinding(),
    ),
    GetPage(name: _Paths.ROOM, page: () => RoomView(), binding: RoomBinding()),
    GetPage(
      name: _Paths.TENANT,
      page: () => TenantView(),
      binding: TenantBinding(),
    ),
    GetPage(
      name: _Paths.ONBOARDING,
      page: () => OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,

      page: () => ProfileScreen(),
      // page: () => ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: _Paths.AUTHENTICATION,
      page: () => SignUpView(),
      binding: AuthenticationBinding(),
    ),
    // GetPage(
    //   name: _Paths.PAYMENT,
    //   page: () => PaymentView(),
    //   binding: PaymentBinding(),
    // ),
  ];
}
