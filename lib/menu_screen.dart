import 'package:flutter/material.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A0F2C),
      body: Center(
        child: Text(
          "القائمة الجانبية",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
    );
  }
}
