import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_requests_screen.dart'; // هنكربته حالاً

class AdminHomeScreen extends StatelessWidget {
  final String adminName;
  const AdminHomeScreen({super.key, required this.adminName});

  @override
  Widget build(BuildContext context) {
    final List<String> universities = [
      "EST",
      "المعهد العالي للهندسه والتكنولوجيا",
      "جامعة دريا",
      "جامعة اللوتس",
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("مرحباً مهندس: $adminName"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.pending_actions, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminRequestsScreen()),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: universities.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.school, color: Colors.blue),
              title: Text(universities[index]),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        UniversityFacultiesScreen(uniName: universities[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// الكلاس التاني في نفس الملف (الكليات)
class UniversityFacultiesScreen extends StatelessWidget {
  final String uniName;
  UniversityFacultiesScreen({super.key, required this.uniName});

  final Map<String, List<String>> facultiesMap = {
    "EST": [
      "علوم الحاسب",
      "الإعلام",
      "الإدارة",
      "العلوم الصحية",
      "التمريض",
      "السياحة",
    ],
    "المعهد العالي للهندسه والتكنولوجيا": ["هندسة"],
    "جامعة دريا": [
      "الصيدلة",
      "طب الفم والأسنان",
      "العلاج الطبيعي",
      "إدارة الأعمال",
    ],
    "جامعة اللوتس": [
      "طب الفم والأسنان",
      "العلاج الطبيعي",
      "التمريض",
      "الهندسة",
      "الحاسبات",
      "الإدارة",
    ],
  };

  @override
  Widget build(BuildContext context) {
    List<String> faculties = facultiesMap[uniName] ?? [];
    return Scaffold(
      appBar: AppBar(title: Text("كليات $uniName")),
      body: ListView.builder(
        itemCount: faculties.length,
        itemBuilder: (context, index) {
          return ExpansionTile(
            title: Text(
              faculties[index],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              _roleItem(context, "Dean", "العميد", faculties[index]),
              _roleItem(context, "Doctor", "الدكاترة", faculties[index]),
              _roleItem(context, "Student", "الطلاب", faculties[index]),
            ],
          );
        },
      ),
    );
  }

  Widget _roleItem(
    BuildContext context,
    String role,
    String label,
    String faculty,
  ) {
    return ListTile(
      title: Text(label),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              UsersListScreen(uni: uniName, role: role, faculty: faculty),
        ),
      ),
    );
  }
}

// الكلاس التالت (عرض القائمة)
class UsersListScreen extends StatelessWidget {
  final String uni, role, faculty;
  const UsersListScreen({
    super.key,
    required this.uni,
    required this.role,
    required this.faculty,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("قائمة $role")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('university', isEqualTo: uni)
            .where('faculty', isEqualTo: faculty)
            .where('role', isEqualTo: role)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          return ListView(
            children: snapshot.data!.docs.map((doc) {
              var data = doc.data() as Map<String, dynamic>;
              return ListTile(
                title: Text(data['fullName']),
                onTap: () => showModalBottomSheet(
                  context: context,
                  builder: (_) => Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "بيانات: ${data['fullName']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text("الهاتف: ${data['phone']}"),
                        Text("الإيميل: ${data['email']}"),
                        if (data['idNumber'] != null)
                          Text("رقم البطاقة: ${data['idNumber']}"),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
