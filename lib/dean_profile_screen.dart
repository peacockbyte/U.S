import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeanProfileScreen extends StatefulWidget {
  const DeanProfileScreen({super.key});

  @override
  State<DeanProfileScreen> createState() => _DeanProfileScreenState();
}

class _DeanProfileScreenState extends State<DeanProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  String? imageUrl;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // جلب البيانات الأولية عند فتح الصفحة
  Future<void> loadProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      if (doc.exists) {
        setState(() {
          imageUrl = doc.data()?['profileImage'];
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
      _showMessage("خطأ في تحميل البيانات: $e");
    }
  }

  // دالة اختيار الصورة ورفعها
  Future<void> pickImage() async {
    // التحقق إذا كانت الصورة موجودة مسبقاً (قاعدتك: ممنوع التغيير بعد الحفظ)
    if (imageUrl != null) {
      _showMessage("لا يمكن تغيير الصورة الشخصية بعد حفظها 🔒");
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 50, // تقليل الحجم لسرعة الرفع وتوفير المساحة
    );

    if (picked == null) return;

    setState(() => loading = true);

    try {
      File file = File(picked.path);

      // 1. تحديد المسار في Firebase Storage
      final ref = FirebaseStorage.instance
          .ref()
          .child('dean_profiles')
          .child('${user!.uid}.jpg');

      // 2. رفع الملف
      await ref.putFile(file);

      // 3. الحصول على رابط التحميل (URL)
      final url = await ref.getDownloadURL();

      // 4. تحديث الرابط في Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({'profileImage': url});

      setState(() {
        imageUrl = url;
        loading = false;
      });

      _showMessage("تم رفع الصورة وحفظها بنجاح ✅");
    } catch (e) {
      setState(() => loading = false);
      _showMessage("حدث خطأ أثناء الرفع: ${e.toString()}");
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("الملف الشخصي للعميد"),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // قسم صورة البروفايل
                GestureDetector(
                  onTap: pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 70,
                        backgroundColor: Colors.blue.shade50,
                        backgroundImage: imageUrl != null
                            ? NetworkImage(imageUrl!)
                            : null,
                        child: imageUrl == null
                            ? const Icon(
                                Icons.add_a_photo,
                                size: 50,
                                color: Colors.blue,
                              )
                            : null,
                      ),
                      if (imageUrl == null)
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.blue,
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // عرض البيانات الشخصية في كروت منسقة
                _infoCard(
                  "الاسم الكامل",
                  data['fullName'] ?? "غير متوفر",
                  Icons.person,
                ),
                _infoCard(
                  "البريد الإلكتروني",
                  data['email'] ?? "",
                  Icons.email,
                ),
                _infoCard(
                  "الجامعة",
                  data['university'] ?? "",
                  Icons.account_balance,
                ),
                _infoCard("الكلية", data['faculty'] ?? "", Icons.school),

                const SizedBox(height: 25),

                // رسالة التنبيه الخاصة بالصورة
                if (imageUrl != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "تم توثيق الصورة الشخصية بنجاح. لا يمكن التغيير حالياً لدواعي أمنية.",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ويدجت لعرض البيانات بشكل احترافي
  Widget _infoCard(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          title,
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
