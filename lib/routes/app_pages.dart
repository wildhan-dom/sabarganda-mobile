import 'package:get/get.dart';
import 'package:kosong/binding/mainwrapper_binding.dart';
import 'package:kosong/binding/mainwrapper_view.dart';
import 'package:kosong/modules/dashboard/dashboard_binding.dart';
import 'package:kosong/modules/dashboard/dashboard_view.dart';
import 'package:kosong/modules/inventaris/inventaris_binding.dart';
import 'package:kosong/modules/inventaris/inventaris_detail_view.dart';
import 'package:kosong/modules/inventaris/inventaris_view.dart';
import 'package:kosong/modules/login/login_binding.dart';
import 'package:kosong/modules/login/login_view.dart';
import 'package:kosong/modules/maintenance/maintenance_binding.dart';
import 'package:kosong/modules/maintenance/maintenance_detail_view.dart';
import 'package:kosong/modules/maintenance/maintenance_view.dart';
import 'package:kosong/modules/register/register_binding.dart';
import 'package:kosong/modules/register/register_view.dart';
import 'package:kosong/modules/unit/unit_binding.dart';
import 'package:kosong/modules/unit/unit_detail_view.dart';
import 'package:kosong/modules/unit/unit_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: Routes.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: Routes.MAIN,
      page: () => const MainWrapperView(),
      binding: MainWrapperBinding(),
    ),
    GetPage(
      name: Routes.MAINTENANCES,
      page: () => const MaintenanceView(),
      binding: MaintenanceBinding(),
    ),
    GetPage(
      name: Routes.MAINTENANCE_DETAIL,
      page: () => const MaintenanceDetailView(),
      binding: MaintenanceBinding(),
    ),
    GetPage(
      name: Routes.UNITS,
      page: () => const UnitView(),
      binding: UnitBinding(),
    ),
    GetPage(
      name: Routes.UNIT_DETAIL,
      page: () => const UnitDetailView(),
      binding: UnitBinding(),
    ),
    GetPage(
      name: Routes.INVENTARIS,
      page: () => const InventarisView(),
      binding: InventarisBinding(),
    ),
    GetPage(
      name: Routes.INVENTARIS_DETAIL,
      page: () => const InventarisDetailView(),
      binding: InventarisBinding(),
    ),
  ];
}