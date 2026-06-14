import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;
import 'dean_doctors_screen.dart';
import 'dean_students_screen.dart';
import 'dean_add_news_screen.dart';
import 'dean_profile_screen.dart';
import 'login_screen.dart';

class DeanHomeScreen extends StatefulWidget {
  final String deanName;
  final String university;
  final String faculty;

  const DeanHomeScreen({
    super.key,
    required this.deanName,
    required this.university,
    required this.faculty,
  });

  @override
  State<DeanHomeScreen> createState() => _DeanHomeScreenState();
}

class _DeanHomeScreenState extends State<DeanHomeScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;

  late AnimationController _fadeController;
  late AnimationController _particleController;
  late Animation<double> _fadeAnim;

  // Colors
  static const _bg = Color(0xff060B18);
  static const _surface = Color(0xff0D1525);
  static const _surfaceLight = Color(0xff111D30);
  static const _accent = Color(0xff00BFFF);
  static const _border = Color(0xff1A2840);
  static const _textSecondary = Color(0xff8899AA);
  static const _gold = Color(0xffFFD740);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    )..forward();
    _particleController = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat();
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Particles
          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) => CustomPaint(
              painter: _DeanParticlePainter(_particleController.value),
              size: Size(size.width, size.height),
            ),
          ),

          // Radial glow
          const SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.7),
                  radius: 0.9,
                  colors: [Color(0x1800BFFF), Color(0x00060B18)],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOut,
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: _currentIndex == 0
                          ? _buildHome()
                          : const DeanProfileScreen(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Header ──
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff1A2F1A), Color(0xff0D1A0D)],
              ),
              border: Border.all(
                color: _gold.withValues(alpha: 0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _gold.withValues(alpha: 0.2),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(
              Icons.account_balance_outlined,
              color: _gold,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.deanName.isNotEmpty
                      ? 'د. ${widget.deanName}'
                      : 'لوحة العميد',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.faculty.isNotEmpty ? widget.faculty : 'عميد الكلية',
                  style: const TextStyle(color: _textSecondary, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Logout button
          GestureDetector(
            onTap: _logout,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xff1A0D0D),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xff3A1515)),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xffFF6B6B),
                size: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Home tab ──
  Widget _buildHome() {
    return SingleChildScrollView(
      key: const ValueKey('home'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUniversityCard(),
          const SizedBox(height: 20),
          _buildSectionLabel('الإحصائيات'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  label: 'الدكاترة',
                  icon: Icons.person_outline_rounded,
                  color: const Color(0xff9C88FF),
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .where('role', isEqualTo: 'Doctor')
                      .where('university', isEqualTo: widget.university)
                      .where('faculty', isEqualTo: widget.faculty)
                      .snapshots(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  label: 'الطلبة',
                  icon: Icons.school_outlined,
                  color: _accent,
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .where('role', isEqualTo: 'Student')
                      .where('university', isEqualTo: widget.university)
                      .where('faculty', isEqualTo: widget.faculty)
                      .snapshots(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildNewsStatCard(),
          const SizedBox(height: 24),
          _buildSectionLabel('الإجراءات'),
          const SizedBox(height: 12),
          _buildActionCard(
            label: 'عرض الدكاترة',
            subtitle: 'تصفح قائمة دكاترة الكلية',
            icon: Icons.person_search_rounded,
            color: const Color(0xff9C88FF),
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, animation, __) => DeanDoctorsScreen(
                  university: widget.university,
                  faculty: widget.faculty,
                ),
                transitionsBuilder: (_, animation, __, child) =>
                    FadeTransition(opacity: animation, child: child),
                transitionDuration: const Duration(milliseconds: 400),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildActionCard(
            label: 'عرض الطلبة',
            subtitle: 'تصفح قائمة طلبة الكلية',
            icon: Icons.groups_rounded,
            color: _accent,
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, animation, __) => DeanStudentsScreen(
                  university: widget.university,
                  faculty: widget.faculty,
                ),
                transitionsBuilder: (_, animation, __, child) =>
                    FadeTransition(opacity: animation, child: child),
                transitionDuration: const Duration(milliseconds: 400),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildActionCard(
            label: 'نشر خبر جديد',
            subtitle: 'أرسل إعلاناً لطلبة ودكاترة الكلية',
            icon: Icons.campaign_rounded,
            color: _gold,
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, animation, __) => DeanAddNewsScreen(
                  university: widget.university,
                  faculty: widget.faculty,
                ),
                transitionsBuilder: (_, animation, __, child) =>
                    FadeTransition(opacity: animation, child: child),
                transitionDuration: const Duration(milliseconds: 400),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── University card ──
  Widget _buildUniversityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _gold.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gold.withValues(alpha: 0.3)),
            ),
            child: const Icon(
              Icons.account_balance_outlined,
              color: _gold,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.university.isNotEmpty ? widget.university : 'الجامعة',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  widget.faculty.isNotEmpty ? widget.faculty : 'الكلية',
                  style: TextStyle(
                    color: _gold.withValues(alpha: 0.75),
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _gold.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'عميد',
              style: TextStyle(
                color: _gold,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section label ──
  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: _accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: _textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // ── Stat card ──
  Widget _buildStatCard({
    required String label,
    required IconData icon,
    required Color color,
    required Stream<QuerySnapshot> stream,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.docs.length ?? 0;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(height: 12),
              isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color,
                      ),
                    )
                  : Text(
                      '$count',
                      style: TextStyle(
                        color: color,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: _textSecondary, fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── News stat card (full width) ──
  Widget _buildNewsStatCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('news')
          .where('university', isEqualTo: widget.university)
          .where('faculty', isEqualTo: widget.faculty)
          .snapshots(),
      builder: (context, snapshot) {
        final count = snapshot.data?.docs.length ?? 0;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0x0CFF6B35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x22FF6B35)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0x15FF6B35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  color: Color(0xffFF6B35),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الأخبار المنشورة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'إعلانات الكلية النشطة',
                      style: TextStyle(color: _textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xffFF6B35),
                      ),
                    )
                  : Text(
                      '$count',
                      style: const TextStyle(
                        color: Color(0xffFF6B35),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  // ── Action card ──
  Widget _buildActionCard({
    required String label,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: _textSecondary.withValues(alpha: 0.5),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  // ── Bottom nav ──
  Widget _buildBottomNav() {
    const items = [
      (Icons.home_rounded, Icons.home_outlined, 'الرئيسية'),
      (Icons.person_rounded, Icons.person_outline_rounded, 'حسابي'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final isSelected = _currentIndex == i;
              final item = items[i];
              return GestureDetector(
                onTap: () => setState(() => _currentIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0x1500BFFF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? Border.all(color: const Color(0x3300BFFF))
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? item.$1 : item.$2,
                        color: isSelected ? _accent : _textSecondary,
                        size: 22,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        style: TextStyle(
                          color: isSelected ? _accent : _textSecondary,
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Particle painter ──
class _DeanParticlePainter extends CustomPainter {
  final double progress;
  static final List<_DParticle> _particles = List.generate(
    25,
    (i) => _DParticle(i),
  );

  const _DeanParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final t = (progress + p.offset) % 1.0;
      final x = p.x * size.width;
      final y = size.height - (t * (size.height + 80)) + 40;
      final opacity = math.sin(t * math.pi) * 0.35 * p.opacity;
      if (opacity <= 0) continue;
      canvas.drawCircle(
        Offset(x, y),
        p.radius,
        Paint()
          ..color = Color.fromRGBO(0, 191, 255, opacity)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_DeanParticlePainter old) => old.progress != progress;
}

class _DParticle {
  final double x;
  final double offset;
  final double radius;
  final double opacity;

  _DParticle(int seed)
    : x = math.Random(seed * 3797).nextDouble(),
      offset = math.Random(seed * 3797 + 1).nextDouble(),
      radius = math.Random(seed * 3797 + 2).nextDouble() * 1.2 + 0.4,
      opacity = math.Random(seed * 3797 + 3).nextDouble() * 0.35 + 0.1;
}
