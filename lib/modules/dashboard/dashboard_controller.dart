import 'package:get/get.dart';
import 'package:kosong/services/api_service.dart';

typedef JsonMap = Map<String, dynamic>;

class DashboardController extends GetxController {
  final user = <String, dynamic>{}.obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  final summary = <String, dynamic>{}.obs;
  final costTrend = <JsonMap>[].obs;
  final inventarisKondisi = <JsonMap>[].obs;
  final approvalQueue = <JsonMap>[].obs;
  final recentMaintenances = <JsonMap>[].obs;

  @override
  void onInit() {
    super.onInit();
    user.assignAll(ApiService.currentUser);
    fetchDashboardData();
  }

  Future<void> fetchDashboardData({bool showLoader = true}) async {
    if (showLoader) {
      isLoading.value = true;
    }
    errorMessage.value = '';

    try {
      final response = await ApiService.get('/dashboard');

      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
     final data = rawData is Map
         ? Map<String, dynamic>.from(rawData)
         : <String, dynamic>{};

     final rawSummary = data['summary'];
     summary.assignAll(
       rawSummary is Map
           ? Map<String, dynamic>.from(rawSummary)
           : <String, dynamic>{},
     );

        costTrend.assignAll(_asList(data['cost_trend']));
        inventarisKondisi.assignAll(_asList(data['inventaris_kondisi']));
        approvalQueue.assignAll(_asList(data['approval_queue']));
        recentMaintenances.assignAll(_asList(data['recent_maintenances']));
      } else if (response.statusCode != 401) {
        errorMessage.value = ApiService.extractMessage(
          response,
          'Gagal memuat data dashboard.',
        );
      }
    } catch (_) {
      errorMessage.value = 'Tidak dapat terhubung ke server Laravel.';
    } finally {
      isLoading.value = false;
    }
  }

  List<JsonMap> _asList(dynamic raw) {
    final result = <JsonMap>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          result.add(Map<String, dynamic>.from(item));
        }
      }
    }
    return result;
  }
}