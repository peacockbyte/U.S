import 'package:flutter/material.dart';

class StudentCardScreen extends StatelessWidget {
  const StudentCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A0F2C),
      body: Center(
        child: Text(
          "صفحة الكارنيه",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
    );
  }
}
