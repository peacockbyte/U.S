import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("طلبات الانضمام")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('isApproved', isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty)
            return const Center(child: Text("لا توجد طلبات معلقة"));

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var user = doc.data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  title: Text(user['fullName']),
                  subtitle: Text("${user['role']} - ${user['university']}"),
                  trailing: ElevatedButton(
                    onPressed: () => FirebaseFirestore.instance
                        .collection('users')
                        .doc(doc.id)
                        .update({'isApproved': true}),
                    child: const Text("قبول"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
