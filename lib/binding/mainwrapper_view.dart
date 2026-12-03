import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/binding/empty.dart';
import 'package:kosong/binding/mainwrapper_controller.dart';
import 'package:kosong/binding/profile_view.dart';
import 'package:kosong/modules/dashboard/dashboard_view.dart';


class MainWrapperView extends GetView<MainWrapperController> {
  const MainWrapperView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF22396F);

    // Daftar halaman yang dimasukkan ke dalam navbar
    final List<Widget> pages = [
      const DashboardView(),
      const EmptyView(),
      const ProfileView(),
    ];

    return Scaffold(
      body: Obx(() => IndexedStack(
            index: controller.selectedIndex.value,
            children: pages,
          )),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
            currentIndex: controller.selectedIndex.value,
            onTap: controller.changeIndex,
            selectedItemColor: primaryColor,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors.white,
            elevation: 8,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.insert_drive_file_outlined),
                activeIcon: Icon(Icons.insert_drive_file),
                label: 'Kosong',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          )),
    );
  }
}