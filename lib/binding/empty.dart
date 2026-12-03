import 'package:flutter/material.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Kosong'),
        backgroundColor: const Color(0xFF22396F),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Ini adalah halaman kosong',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),
    );
  }
}