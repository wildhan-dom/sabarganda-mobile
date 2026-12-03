import 'package:get/get.dart'; //[cite: 4]
import 'package:kosong/binding/mainwrapper_binding.dart';
import 'app_routes.dart'; //[cite: 4]
import 'package:kosong/binding/mainwrapper_view.dart';

// Import Login
import '../modules/login/login_view.dart'; //[cite: 4]
import '../modules/login/login_binding.dart'; //[cite: 4]
// Import Register
import '../modules/register/register_view.dart'; //[cite: 4]
import '../modules/register/register_binding.dart'; //[cite: 4]
// Import Dashboard
import '../modules/dashboard/dashboard_view.dart'; //[cite: 4]
import '../modules/dashboard/dashboard_binding.dart'; //[cite: 4]



class AppPages { //[cite: 4]
  static final pages = [ //[cite: 4]
    GetPage( //[cite: 4]
      name: Routes.LOGIN, //[cite: 4]
      page: () => const LoginView(), //[cite: 4]
      binding: LoginBinding(), //[cite: 4]
    ), //[cite: 4]
    GetPage( //[cite: 4]
      name: Routes.REGISTER, //[cite: 4]
      page: () => const RegisterView(), //[cite: 4]
      binding: RegisterBinding(), //[cite: 4]
    ), //[cite: 4]
    GetPage( //[cite: 4]
      name: Routes.DASHBOARD, //[cite: 4]
      page: () => const DashboardView(), //[cite: 4]
      binding: DashboardBinding(), //[cite: 4]
    ), 
    GetPage(
      name: Routes.MAIN,
      page: () => const MainWrapperView(),
      binding: MainWrapperBinding(),
    ),
  ]; //[cite: 4]
} //[cite: 4]