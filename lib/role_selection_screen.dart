import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'register_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with TickerProviderStateMixin {
  String? _selectedRole;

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

  final List<_RoleItem> _roles = const [
    _RoleItem(
      key: 'Student',
      label: 'طالب',
      subtitle: 'الوصول للمحاضرات والدرجات والجداول',
      icon: Icons.school_rounded,
    ),
    _RoleItem(
      key: 'Doctor',
      label: 'دكتور',
      subtitle: 'إدارة المقررات وتسجيل الدرجات',
      icon: Icons.person_outline_rounded,
    ),
    _RoleItem(
      key: 'Dean',
      label: 'عميد',
      subtitle: 'الإشراف على الكلية والتقارير',
      icon: Icons.account_balance_outlined,
    ),
    _RoleItem(
      key: 'Admin',
      label: 'مدير النظام',
      subtitle: 'التحكم الكامل في المنصة',
      icon: Icons.admin_panel_settings_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    _particleController = AnimationController(
      duration: const Duration(seconds: 10),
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

  void _proceed() {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text(
                'من فضلك اختر نوع الحساب أولاً',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: const Color(0xff1A3A5C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) =>
            RegisterScreen(selectedRole: _selectedRole!),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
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
              painter: _RoleParticlePainter(_particleController.value),
              size: Size(size.width, size.height),
            ),
          ),

          // Radial glow
          const SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.5),
                  radius: 1.0,
                  colors: [Color(0x2200BFFF), Color(0x00060B18)],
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
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTopSection(),
                          const SizedBox(height: 28),
                          Expanded(
                            child: ListView.separated(
                              itemCount: _roles.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, i) =>
                                  _buildRoleCard(_roles[i], i),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildNextButton(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _border),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _textSecondary,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر نوع حسابك',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'حدد دورك في المنظومة التعليمية',
                  style: TextStyle(color: _textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0x1500BFFF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x3300BFFF)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _accent,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _selectedRole != null
                      ? _roles.firstWhere((r) => r.key == _selectedRole).label
                      : 'Role',
                  style: const TextStyle(
                    color: _accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Top section ──
  Widget _buildTopSection() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff0D2137), Color(0xff091424)],
            ),
            border: Border.all(color: const Color(0x9900BFFF), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3300BFFF),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.diversity_3_rounded,
            size: 22,
            color: _accent,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ما هو دورك؟',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'اختر الدور المناسب للمتابعة',
                style: TextStyle(color: _textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Role card ──
  Widget _buildRoleCard(_RoleItem role, int index) {
    final isSelected = _selectedRole == role.key;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0x1500BFFF) : _surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? _accent : _border,
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: isSelected
            ? [
                const BoxShadow(
                  color: Color(0x2200BFFF),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _selectedRole = role.key),
        splashColor: const Color(0x1500BFFF),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Icon container
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0x2500BFFF)
                      : const Color(0xff0D1525),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? const Color(0x5500BFFF) : _border,
                  ),
                ),
                child: Icon(
                  role.icon,
                  color: isSelected ? _accent : _textSecondary,
                  size: 22,
                ),
              ),

              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.label,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xCCFFFFFF),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      role.subtitle,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0x99FFFFFF)
                            : _textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Radio indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? _accent : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? _accent : _border,
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded, color: _bg, size: 14)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Next button ──
  Widget _buildNextButton() {
    final isEnabled = _selectedRole != null;

    return AnimatedOpacity(
      opacity: isEnabled ? 1.0 : 0.5,
      duration: const Duration(milliseconds: 250),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          style:
              ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: _bg,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                shadowColor: const Color(0x6600BFFF),
              ).copyWith(
                overlayColor: WidgetStateProperty.all(const Color(0x26FFFFFF)),
              ),
          onPressed: _proceed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isEnabled
                    ? 'متابعة كـ ${_roles.firstWhere((r) => r.key == _selectedRole).label}'
                    : 'اختر دورك أولاً',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              if (isEnabled) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 17),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Role item model ──
class _RoleItem {
  final String key;
  final String label;
  final String subtitle;
  final IconData icon;

  const _RoleItem({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.icon,
  });
}

// ── Particle painter ──
class _RoleParticlePainter extends CustomPainter {
  final double progress;

  static final List<_RParticle> _particles = List.generate(
    28,
    (i) => _RParticle(i),
  );

  const _RoleParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final t = (progress + p.offset) % 1.0;
      final x = p.x * size.width;
      final y = size.height - (t * (size.height + 80)) + 40;
      final opacity = math.sin(t * math.pi) * 0.4 * p.opacity;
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
  bool shouldRepaint(_RoleParticlePainter old) => old.progress != progress;
}

class _RParticle {
  final double x;
  final double offset;
  final double radius;
  final double opacity;

  _RParticle(int seed)
    : x = math.Random(seed * 3571).nextDouble(),
      offset = math.Random(seed * 3571 + 1).nextDouble(),
      radius = math.Random(seed * 3571 + 2).nextDouble() * 1.2 + 0.4,
      opacity = math.Random(seed * 3571 + 3).nextDouble() * 0.4 + 0.1;
}
