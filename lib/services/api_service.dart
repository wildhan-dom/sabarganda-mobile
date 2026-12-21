import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService._();

  // Untuk Flutter Web (Chrome) pakai 127.0.0.1:8000
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static final GetStorage _storage = GetStorage();

  static String get token => (_storage.read('token') ?? '').toString();

  static Map<String, dynamic> get currentUser {
    final stored = _storage.read('user');
    if (stored is Map) {
      return Map<String, dynamic>.from(stored);
    }
    return {};
  }

  static String get currentRole =>
      (currentUser['role'] ?? '').toString().trim().toLowerCase();

  static bool get isSpv =>
      currentRole == 'spv' || currentRole == 'supervisor';

  static bool get isOwner => currentRole == 'owner';

  static String get roleLabel {
    if (isSpv) return 'Supervisor (SPV)';
    if (isOwner) return 'Owner';
    return currentRole.isEmpty ? 'User' : currentRole.toUpperCase();
  }

  static Map<String, String> headers({bool auth = true}) {
    final map = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (auth && token.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }
    return map;
  }

  static Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final cleanedQuery = queryParameters == null
        ? null
        : (Map<String, String>.from(queryParameters)
          ..removeWhere((_, v) => v.trim().isEmpty));

    return Uri.parse('$baseUrl$path').replace(
      queryParameters: (cleanedQuery == null || cleanedQuery.isEmpty)
          ? null
          : cleanedQuery,
    );
  }

  static Future<http.Response> get(
    String path, {
    Map<String, String>? query,
  }) async {
    final res = await http
        .get(buildUri(path, query), headers: headers())
        .timeout(const Duration(seconds: 20));
    _handleUnauthorized(res.statusCode);
    return res;
  }

  static Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final res = await http
        .post(
          buildUri(path),
          headers: headers(auth: auth),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    if (auth) _handleUnauthorized(res.statusCode);
    return res;
  }

  static Future<http.Response> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final res = await http
        .patch(
          buildUri(path),
          headers: headers(),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    _handleUnauthorized(res.statusCode);
    return res;
  }

  static Map<String, dynamic> decodeBody(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return {};
  }

  static String extractMessage(http.Response res, String fallback) {
    final body = decodeBody(res);
    final msg = body['message']?.toString();
    if (msg != null && msg.trim().isNotEmpty) {
      return msg;
    }
    return fallback;
  }

  static void clearSession() {
    _storage.remove('token');
    _storage.remove('user');
  }

  static void _handleUnauthorized(int statusCode) {
    if (statusCode == 401) {
      clearSession();
      if (Get.currentRoute != '/login') {
        Get.snackbar(
          'Sesi Berakhir',
          'Silakan login kembali.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        Get.offAllNamed('/login');
      }
    }
  }

  static String formatRupiah(num value) {
    final rounded = value.round().abs().toString();
    final formatted = rounded.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return value < 0 ? '-Rp $formatted' : 'Rp $formatted';
  }

  static double toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class AppColors {
  static const Color navy = Color(0xFF22396F);
  static const Color yellow = Color(0xFFFDC732);
  static const Color background = Color(0xFFF8F9FB);
  static const Color fieldFill = Color(0xFFF1F3F6);
  static const Color textMuted = Color(0xFF5D657A);
}