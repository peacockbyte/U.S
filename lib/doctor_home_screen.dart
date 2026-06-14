import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'doctor_profile_screen.dart';
import 'doctor_posts_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  String doctorName = "";
  List<String> doctorUniversities = [];
  String? selectedUniversity;
  String? selectedFaculty;

  final Map<String, List<String>> universities = {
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
      "الهندسة",
      "التمريض",
      "الحاسبات وتكنولوجيا المعلومات والذكاء الاصطناعي",
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadDoctorData();
  }

  Future<void> _loadDoctorData() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    var doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    var data = doc.data()!;
    doctorName = data['fullName'];
    doctorUniversities = List<String>.from(data['universities'] ?? []);

    if (doctorUniversities.isNotEmpty) {
      selectedUniversity = doctorUniversities.first;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<String> faculties = selectedUniversity != null
        ? universities[selectedUniversity] ?? []
        : [];

    return Scaffold(
      appBar: AppBar(
        title: Text("د. $doctorName"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pop(context);
            },
          ),
        ],
      ),

      body: doctorUniversities.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // اختيار الجامعة
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<String>(
                    value: selectedUniversity,
                    decoration: const InputDecoration(
                      labelText: "اختر الجامعة",
                      border: OutlineInputBorder(),
                    ),
                    items: doctorUniversities
                        .map(
                          (uni) =>
                              DropdownMenuItem(value: uni, child: Text(uni)),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedUniversity = val;
                        selectedFaculty = null;
                      });
                    },
                  ),
                ),

                // اختيار الكلية
                if (selectedUniversity != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonFormField<String>(
                      value: selectedFaculty,
                      decoration: const InputDecoration(
                        labelText: "اختر الكلية",
                        border: OutlineInputBorder(),
                      ),
                      items: faculties
                          .map(
                            (fac) =>
                                DropdownMenuItem(value: fac, child: Text(fac)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          selectedFaculty = val;
                        });
                      },
                    ),
                  ),

                const SizedBox(height: 15),

                // عرض الطلبة
                Expanded(
                  child: selectedFaculty == null
                      ? const Center(child: Text("اختر كلية لعرض الطلبة"))
                      : StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .where('role', isEqualTo: "Student")
                              .where(
                                'university',
                                isEqualTo: selectedUniversity,
                              )
                              .where('faculty', isEqualTo: selectedFaculty)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            var students = snapshot.data!.docs;

                            if (students.isEmpty) {
                              return const Center(child: Text("لا يوجد طلاب"));
                            }

                            return ListView.builder(
                              itemCount: students.length,
                              itemBuilder: (context, index) {
                                var data =
                                    students[index].data()
                                        as Map<String, dynamic>;

                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: ListTile(
                                    title: Text(data['fullName']),
                                    subtitle: Text(
                                      "رقم الهاتف: ${data['phone']}",
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),

      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "الرئيسية"),
          BottomNavigationBarItem(
            icon: Icon(Icons.campaign),
            label: "الإعلانات",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "حسابي"),
        ],
      ),
    );
  }
}
