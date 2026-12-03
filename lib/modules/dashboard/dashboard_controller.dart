import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DashboardController extends GetxController {
  final tempStorage = GetStorage();
  
  // State untuk menyimpan token dan data user yang sedang login
  final token = ''.obs;
  final user = <String, dynamic>{}.obs;

  // State untuk UI DashboardView
  var isLoading = true.obs;
  var totalUser = 0.obs;
  var totalRuangan = 0.obs;
  var totalBooking = 0.obs;
  var ruanganTersedia = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadLocalData();
    fetchDashboardData();
  }

  void _loadLocalData() {
    // Mengambil token dan data user dari login sebelumnya
    token.value = tempStorage.read('token') ?? ''; 
    final storedUser = tempStorage.read('user');
    
    if (storedUser != null && storedUser is Map) {
      user.assignAll(Map<String, dynamic>.from(storedUser));
    }
  }

  void fetchDashboardData() async {
    try {
      isLoading(true);

      // Gunakan 10.0.2.2 untuk emulator Android lokal
      var url = Uri.parse('http://127.0.0.1:8000/api/dashboard');

      var response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token.value}', // Autentikasi user
        },
      );

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        var data = jsonResponse['data'];

        // Inject data dari Laravel ke variabel observabel Flutter
        totalUser.value = data['total_user'] ?? 0;
        totalRuangan.value = data['total_ruangan'] ?? 0;
        totalBooking.value = data['total_booking'] ?? 0;
        ruanganTersedia.value = data['ruangan_tersedia'] ?? 0;
      } else if (response.statusCode == 401) {
        Get.snackbar('Error', 'Sesi login telah habis. Silakan login kembali.');
        Get.offAllNamed('/login'); // Arahkan ke rute login jika token tidak valid
      }
    } catch (e) {
      Get.snackbar('Koneksi Gagal', 'Tidak dapat terhubung ke server Laravel.');
    } finally {
      isLoading(false);
    }
  }
}