import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoctorPostsScreen extends StatefulWidget {
  const DoctorPostsScreen({super.key});

  @override
  State<DoctorPostsScreen> createState() => _DoctorPostsScreenState();
}

class _DoctorPostsScreenState extends State<DoctorPostsScreen> {
  final _postController = TextEditingController();

  Future<void> _addPost() async {
    if (_postController.text.trim().isEmpty) return;

    String uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance.collection('posts').add({
      "doctorId": uid,
      "content": _postController.text.trim(),
      "createdAt": Timestamp.now(),
    });

    _postController.clear();
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("الإعلانات")),
      body: Column(
        children: [
          // إضافة إعلان
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postController,
                    decoration: const InputDecoration(
                      hintText: "اكتب إعلان...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _addPost, child: const Text("نشر")),
              ],
            ),
          ),

          // عرض الإعلانات
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .where('doctorId', isEqualTo: uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var posts = snapshot.data!.docs;

                if (posts.isEmpty) {
                  return const Center(child: Text("لا توجد إعلانات"));
                }

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    var data = posts[index].data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(title: Text(data['content'])),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
