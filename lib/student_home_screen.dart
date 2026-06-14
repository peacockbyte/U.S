import 'package:flutter/material.dart';
import 'student_card_screen.dart';
import 'qr_screen.dart';
import 'gallery_screen.dart';
import 'menu_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentIndex = 2;

  final List<Widget> _pages = const [
    QRScreen(),
    StudentCardScreen(),
    HomeContent(),
    GalleryScreen(),
    MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F2C),
      body: _pages[_currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF0A0F2C),
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: "QR"),
          BottomNavigationBarItem(icon: Icon(Icons.badge), label: "الكرنيه"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "الرئيسية"),
          BottomNavigationBarItem(icon: Icon(Icons.photo), label: "المعرض"),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: "القائمة"),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔹 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.menu, color: Colors.cyanAccent),
                    SizedBox(width: 12),
                    Icon(Icons.person, color: Colors.cyanAccent),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _neonButton("جامعة القاهرة"),
                    const SizedBox(height: 8),
                    _neonButton("كلية الهندسة", small: true),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 25),

            _neonCard(
              child: const Text(
                "محمد أحمد علي محمود",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            _neonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "📌 جدول الدروس",
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text("9:00 - فيزياء", style: TextStyle(color: Colors.white)),
                  Text(
                    "11:00 - رياضيات",
                    style: TextStyle(color: Colors.white),
                  ),
                  Text(
                    "12:00 - التاريخ",
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _neonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "🔔 أخبار الامتحانات",
                    style: TextStyle(
                      color: Colors.purpleAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "تنبيه: تبدأ امتحانات منتصف الفصل يوم السبت القادم.",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _neonButton(String text, {bool small = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: small ? 6 : 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.cyanAccent,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _neonCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent.withOpacity(.5)),
        boxShadow: [
          BoxShadow(color: Colors.cyanAccent.withOpacity(.3), blurRadius: 15),
        ],
      ),
      child: child,
    );
  }
}
