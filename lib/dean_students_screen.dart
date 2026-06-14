import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeanStudentsScreen extends StatelessWidget {
  final String university;
  final String faculty;

  const DeanStudentsScreen({
    super.key,
    required this.university,
    required this.faculty,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الطلبة")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: "Student")
            .where('university', isEqualTo: university)
            .where('faculty', isEqualTo: faculty)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snapshot.data!.docs;

          if (students.isEmpty) {
            return const Center(child: Text("لا يوجد طلبة"));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final data = students[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.school),
                  title: Text(data['name']),
                  subtitle: Text(data['email']),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
