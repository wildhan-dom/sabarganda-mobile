import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

class LoginController extends GetxController {
  // Anda bisa meletakkan logika login di sini nantinya
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var isLoading = false.obs;

  final tempStorage = GetStorage();

  void login() async {
    isLoading.value = true;

    

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text,
          'password': passwordController.text,
        }),
      );
      final responseBody = jsonDecode(response.body);
      if (response.statusCode == 200) { //[cite: 5]
        tempStorage.write('user', responseBody['user']); //[cite: 5]
        tempStorage.write('token', responseBody['access_token']); //[cite: 5]
        Get.snackbar( //[cite: 5]
          "Login Succeess", //[cite: 5]
          "Welcome! " + responseBody['user']['name'], //[cite: 5]
          snackPosition: SnackPosition.BOTTOM, //[cite: 5]
          backgroundColor: Colors.green, //[cite: 5]
          colorText: Colors.white, //[cite: 5]
        );
        
        // UBAH BARIS INI:
        Get.offAllNamed('/main'); 
      } else {
        Get.snackbar(
          "Login Failed",
          "Please Check Your Username and Password!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

      debugPrint(response.body);
    } catch (e) {
      debugPrint('eror: $e');
    }
  }
}
