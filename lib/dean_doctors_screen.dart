import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeanDoctorsScreen extends StatelessWidget {
  final String university;
  final String faculty;

  const DeanDoctorsScreen({
    super.key,
    required this.university,
    required this.faculty,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الدكاترة")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: "Doctor")
            .where('university', isEqualTo: university)
            .where('faculty', isEqualTo: faculty)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final doctors = snapshot.data!.docs;

          if (doctors.isEmpty) {
            return const Center(child: Text("لا يوجد دكاترة"));
          }

          return ListView.builder(
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              final data = doctors[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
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
