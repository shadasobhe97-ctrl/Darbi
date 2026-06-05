import 'package:flutter/material.dart';

class ParentHomeScreen extends StatelessWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الرئيسية"),
      ),
      body: const Center(
        child: Text(
          "مرحباً بولي الأمر",
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}