import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorAddPostScreen extends StatefulWidget {
  final String doctorId;
  final String doctorName;

  const DoctorAddPostScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<DoctorAddPostScreen> createState() => _DoctorAddPostScreenState();
}

class _DoctorAddPostScreenState extends State<DoctorAddPostScreen> {
  final _postController = TextEditingController();

  Future<void> _publishPost() async {
    if (_postController.text.trim().isEmpty) return;

    await FirebaseFirestore.instance.collection('posts').add({
      "doctorId": widget.doctorId,
      "doctorName": widget.doctorName,
      "content": _postController.text.trim(),
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("تم نشر الإعلان ✅")));

    _postController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("نشر إعلان")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _postController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "اكتب الإعلان هنا...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(onPressed: _publishPost, child: const Text("نشر")),
          ],
        ),
      ),
    );
  }
}
