import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String selectedRole;
  const RegisterScreen({super.key, required this.selectedRole});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  late AnimationController _fadeController;
  late AnimationController _particleController;
  late Animation<double> _fadeAnim;

  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  // Controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _ssnController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Dropdowns (Student / Dean)
  String? _selectedUniversity;
  String? _selectedFaculty;
  String? _governorate;

  // Doctor: multi-select
  final List<String> _selectedUniversities = [];
  final Map<String, List<String>> _selectedFaculties = {};

  final Map<String, List<String>> universities = {
    'EST': [
      'علوم الحاسب',
      'الإعلام',
      'الإدارة',
      'العلوم الصحية',
      'التمريض',
      'السياحة',
    ],
    'المعهد العالي للهندسة والتكنولوجيا': ['هندسة'],
    'جامعة دريا': [
      'الصيدلة',
      'طب الفم والأسنان',
      'العلاج الطبيعي',
      'إدارة الأعمال',
    ],
    'جامعة اللوتس': [
      'طب الفم والأسنان',
      'العلاج الطبيعي',
      'التمريض',
      'الهندسة',
      'الحاسبات وتكنولوجيا المعلومات',
      'تكنولوجيا العلوم الصحية التطبيقية',
      'الإدارة والاقتصاد والعلوم السياسية',
    ],
  };

  final List<String> governorates = ['المنيا', 'سوهاج', 'أسيوط'];

  final Map<String, String> _roleSSN = {
    'Doctor': 'ndk6ebs79s',
    'Admin': 'avx62hjs89',
    'Dean': 'sjirvw91d3',
  };

  // Colors
  static const _bg = Color(0xff060B18);
  static const _surface = Color(0xff0D1525);
  static const _surfaceLight = Color(0xff111D30);
  static const _accent = Color(0xff00BFFF);
  static const _border = Color(0xff1A2840);
  static const _textSecondary = Color(0xff8899AA);

  // Role display info
  Map<String, dynamic> get _roleInfo => switch (widget.selectedRole) {
    'Student' => {
      'label': 'طالب',
      'icon': Icons.school_rounded,
      'color': const Color(0xff00BFFF),
    },
    'Doctor' => {
      'label': 'دكتور',
      'icon': Icons.person_outline_rounded,
      'color': const Color(0xff9C88FF),
    },
    'Dean' => {
      'label': 'عميد',
      'icon': Icons.account_balance_outlined,
      'color': const Color(0xffFFD740),
    },
    'Admin' => {
      'label': 'مدير النظام',
      'icon': Icons.admin_panel_settings_outlined,
      'color': const Color(0xffFF6B6B),
    },
    _ => {
      'label': widget.selectedRole,
      'icon': Icons.person_outline_rounded,
      'color': _accent,
    },
  };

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
    _scrollController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _idNumberController.dispose();
    _parentPhoneController.dispose();
    _dobController.dispose();
    _ssnController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── Validators ──
  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'الاسم مطلوب';
    if (v.trim().split(' ').length < 2) return 'يرجى إدخال الاسم رباعياً';
    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.isEmpty) return 'البريد الإلكتروني مطلوب';
    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$').hasMatch(v)) {
      return 'بريد إلكتروني غير صالح';
    }
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.isEmpty) return 'رقم الهاتف مطلوب';
    if (!RegExp(r'^01[0-2,5]\d{8}$').hasMatch(v)) {
      return 'رقم هاتف غير صالح (01XXXXXXXXX)';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
    if (v.length < 8) return 'يجب أن تكون 8 أحرف على الأقل';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'يجب أن تحتوي على حروف';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'يجب أن تحتوي على أرقام';
    return null;
  }

  int get _passwordStrength {
    final p = _passwordController.text;
    int s = 0;
    if (p.length >= 8) s++;
    if (p.contains(RegExp(r'[A-Z]'))) s++;
    if (p.contains(RegExp(r'[0-9]'))) s++;
    if (p.contains(RegExp(r'[!@#\$%^&*]'))) s++;
    return s;
  }

  // ── Firebase register ──
  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    // Extra validations per role
    if (widget.selectedRole == 'Student') {
      if (_selectedUniversity == null ||
          _selectedFaculty == null ||
          _governorate == null) {
        _showError('من فضلك أكمل جميع الحقول المطلوبة');
        return;
      }
    } else if (widget.selectedRole == 'Dean') {
      if (_selectedUniversity == null || _selectedFaculty == null) {
        _showError('من فضلك اختر الجامعة والكلية للعميد');
        return;
      }
      if (_ssnController.text.trim() != _roleSSN['Dean']) {
        _showError('SSN غير صحيح');
        return;
      }
    } else if (widget.selectedRole == 'Doctor') {
      if (_selectedUniversities.isEmpty || _selectedFaculties.isEmpty) {
        _showError('اختر على الأقل جامعة وكلية واحدة');
        return;
      }
      if (_ssnController.text.trim() != _roleSSN['Doctor']) {
        _showError('SSN غير صحيح');
        return;
      }
    } else if (widget.selectedRole == 'Admin') {
      if (_ssnController.text.trim() != _roleSSN['Admin']) {
        _showError('SSN غير صحيح');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final Map<String, dynamic> userData = {
        'fullName': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'role': widget.selectedRole,
        'uid': credential.user!.uid,
        'isApproved': widget.selectedRole == 'Admin',
        'created_at': FieldValue.serverTimestamp(),
      };

      if (widget.selectedRole == 'Student') {
        userData.addAll({
          'idNumber': _idNumberController.text.trim(),
          'parentPhone': _parentPhoneController.text.trim(),
          'dob': _dobController.text.trim(),
          'governorate': _governorate,
          'university': _selectedUniversity,
          'faculty': _selectedFaculty,
        });
      } else if (widget.selectedRole == 'Dean') {
        userData.addAll({
          'university': _selectedUniversity,
          'faculty': _selectedFaculty,
        });
      } else if (widget.selectedRole == 'Doctor') {
        userData.addAll({
          'universities': _selectedUniversities,
          'faculties': _selectedFaculties,
        });
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set(userData);

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      final isAdmin = widget.selectedRole == 'Admin';
      _showSuccess(
        isAdmin
            ? 'تم إنشاء الحساب! يمكنك تسجيل الدخول مباشرة ✅'
            : 'تم إنشاء الحساب! حسابك تحت المراجعة 🔒',
      );

      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => const LoginScreen(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError(_mapError(e.code));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('حدث خطأ غير متوقع، حاول مجدداً');
    }
  }

  String _mapError(String code) => switch (code) {
    'email-already-in-use' => 'البريد الإلكتروني مستخدم بالفعل',
    'weak-password' => 'كلمة المرور ضعيفة جداً',
    'invalid-email' => 'البريد الإلكتروني غير صالح',
    'network-request-failed' => 'تحقق من اتصالك بالإنترنت',
    _ => 'حدث خطأ، حاول مجدداً',
  };

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xffC0392B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xff1A7A4A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1960),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 16)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _accent,
            surface: Color(0xff0D1525),
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      _dobController.text =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  // ── Build ──
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final info = _roleInfo;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _particleController,
            builder: (_, __) => CustomPaint(
              painter: _RegParticlePainter(_particleController.value),
              size: Size(size.width, size.height),
            ),
          ),
          const SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.5),
                  radius: 1.0,
                  colors: [Color(0x2000BFFF), Color(0x00060B18)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  _buildHeader(info),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        children: [
                          _buildRoleBadge(info),
                          const SizedBox(height: 24),

                          // ── Common fields ──
                          _buildSectionTitle(
                            'البيانات الأساسية',
                            Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 14),
                          _buildField(
                            controller: _fullNameController,
                            label: 'الاسم رباعي',
                            hint: 'Mohammed Ali Ahmed Hassan',
                            icon: Icons.badge_outlined,
                            keyboardType: TextInputType.name,
                            validator: _validateName,
                          ),
                          _buildField(
                            controller: _emailController,
                            label: 'البريد الإلكتروني',
                            hint: 'example@domain.com',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                          ),
                          _buildField(
                            controller: _phoneController,
                            label: 'رقم الهاتف',
                            hint: '01XXXXXXXXX',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(11),
                            ],
                            validator: _validatePhone,
                          ),

                          // ── Student fields ──
                          if (widget.selectedRole == 'Student') ...[
                            const SizedBox(height: 8),
                            _buildSectionTitle(
                              'البيانات الإضافية',
                              Icons.school_outlined,
                            ),
                            const SizedBox(height: 14),
                            _buildField(
                              controller: _idNumberController,
                              label: 'رقم البطاقة الوطنية',
                              hint: '14 رقم',
                              icon: Icons.credit_card_outlined,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(14),
                              ],
                              validator: (v) => v == null || v.length != 14
                                  ? 'رقم البطاقة يجب أن يكون 14 رقماً'
                                  : null,
                            ),
                            _buildField(
                              controller: _parentPhoneController,
                              label: 'رقم هاتف ولي الأمر',
                              hint: '01XXXXXXXXX',
                              icon: Icons.phone_callback_outlined,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(11),
                              ],
                              validator: (v) => v == null || v.isEmpty
                                  ? 'رقم ولي الأمر مطلوب'
                                  : null,
                            ),
                            _buildField(
                              controller: _dobController,
                              label: 'تاريخ الميلاد',
                              hint: 'اختر تاريخ ميلادك',
                              icon: Icons.cake_outlined,
                              readOnly: true,
                              onTap: _pickDate,
                              validator: (v) => v == null || v.isEmpty
                                  ? 'تاريخ الميلاد مطلوب'
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            _buildSectionTitle(
                              'بيانات الجامعة',
                              Icons.account_balance_outlined,
                            ),
                            const SizedBox(height: 14),
                            _buildDropdown(
                              label: 'المحافظة',
                              hint: 'اختر محافظتك',
                              icon: Icons.location_on_outlined,
                              value: _governorate,
                              items: governorates,
                              onChanged: (v) =>
                                  setState(() => _governorate = v),
                              validator: (v) =>
                                  v == null ? 'اختر المحافظة' : null,
                            ),
                            _buildDropdown(
                              label: 'الجامعة',
                              hint: 'اختر جامعتك',
                              icon: Icons.school_outlined,
                              value: _selectedUniversity,
                              items: universities.keys.toList(),
                              onChanged: (v) => setState(() {
                                _selectedUniversity = v;
                                _selectedFaculty = null;
                              }),
                              validator: (v) =>
                                  v == null ? 'اختر الجامعة' : null,
                            ),
                            _buildDropdown(
                              label: 'الكلية / القسم',
                              hint: _selectedUniversity == null
                                  ? 'اختر الجامعة أولاً'
                                  : 'اختر كليتك',
                              icon: Icons.apartment_outlined,
                              value: _selectedFaculty,
                              items: _selectedUniversity != null
                                  ? universities[_selectedUniversity]!
                                  : [],
                              enabled: _selectedUniversity != null,
                              onChanged: (v) =>
                                  setState(() => _selectedFaculty = v),
                              validator: (v) =>
                                  v == null ? 'اختر الكلية' : null,
                            ),
                          ],

                          // ── Dean fields ──
                          if (widget.selectedRole == 'Dean') ...[
                            const SizedBox(height: 8),
                            _buildSectionTitle(
                              'نطاق العمادة',
                              Icons.account_balance_outlined,
                            ),
                            const SizedBox(height: 14),
                            _buildDropdown(
                              label: 'الجامعة',
                              hint: 'اختر الجامعة',
                              icon: Icons.school_outlined,
                              value: _selectedUniversity,
                              items: universities.keys.toList(),
                              onChanged: (v) => setState(() {
                                _selectedUniversity = v;
                                _selectedFaculty = null;
                              }),
                              validator: (v) =>
                                  v == null ? 'اختر الجامعة' : null,
                            ),
                            _buildDropdown(
                              label: 'الكلية',
                              hint: _selectedUniversity == null
                                  ? 'اختر الجامعة أولاً'
                                  : 'اختر الكلية',
                              icon: Icons.apartment_outlined,
                              value: _selectedFaculty,
                              items: _selectedUniversity != null
                                  ? universities[_selectedUniversity]!
                                  : [],
                              enabled: _selectedUniversity != null,
                              onChanged: (v) =>
                                  setState(() => _selectedFaculty = v),
                              validator: (v) =>
                                  v == null ? 'اختر الكلية' : null,
                            ),
                            _buildSsnField(),
                          ],

                          // ── Doctor fields ──
                          if (widget.selectedRole == 'Doctor') ...[
                            const SizedBox(height: 8),
                            _buildSectionTitle(
                              'الجامعات والكليات',
                              Icons.account_balance_outlined,
                            ),
                            const SizedBox(height: 14),
                            _buildDoctorUniversities(),
                            _buildSsnField(),
                          ],

                          // ── Admin SSN ──
                          if (widget.selectedRole == 'Admin') ...[
                            const SizedBox(height: 8),
                            _buildSectionTitle(
                              'صلاحية الوصول',
                              Icons.admin_panel_settings_outlined,
                            ),
                            const SizedBox(height: 14),
                            _buildSsnField(),
                          ],

                          // ── Password ──
                          const SizedBox(height: 8),
                          _buildSectionTitle(
                            'كلمة المرور',
                            Icons.lock_outline_rounded,
                          ),
                          const SizedBox(height: 14),
                          _buildField(
                            controller: _passwordController,
                            label: 'كلمة المرور',
                            hint: '8 أحرف وأرقام على الأقل',
                            icon: Icons.lock_outline_rounded,
                            obscureText: !_showPassword,
                            onChanged: (_) => setState(() {}),
                            suffixIcon: _toggleVisibility(
                              visible: _showPassword,
                              onTap: () => setState(
                                () => _showPassword = !_showPassword,
                              ),
                            ),
                            validator: _validatePassword,
                          ),
                          if (_passwordController.text.isNotEmpty)
                            _buildPasswordStrength(),
                          _buildField(
                            controller: _confirmPasswordController,
                            label: 'تأكيد كلمة المرور',
                            hint: 'أعد إدخال كلمة المرور',
                            icon: Icons.lock_reset_outlined,
                            obscureText: !_showConfirmPassword,
                            suffixIcon: _toggleVisibility(
                              visible: _showConfirmPassword,
                              onTap: () => setState(
                                () => _showConfirmPassword =
                                    !_showConfirmPassword,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty)
                                return 'تأكيد كلمة المرور مطلوب';
                              if (v != _passwordController.text)
                                return 'كلمتا المرور غير متطابقتين';
                              return null;
                            },
                          ),

                          const SizedBox(height: 28),
                          _buildSubmitButton(),
                          const SizedBox(height: 16),
                          _buildLoginLink(),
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
  Widget _buildHeader(Map<String, dynamic> info) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تسجيل ${info['label']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'أدخل بياناتك لإنشاء حسابك',
                  style: TextStyle(color: _textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: (info['color'] as Color).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: (info['color'] as Color).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  info['icon'] as IconData,
                  color: info['color'] as Color,
                  size: 13,
                ),
                const SizedBox(width: 5),
                Text(
                  info['label'] as String,
                  style: TextStyle(
                    color: info['color'] as Color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Role badge ──
  Widget _buildRoleBadge(Map<String, dynamic> info) {
    final color = info['color'] as Color;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Icon(info['icon'] as IconData, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تسجيل كـ ${info['label']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.selectedRole == 'Admin'
                        ? 'الحساب يُفعَّل فوراً بعد التسجيل'
                        : 'الحساب يحتاج موافقة الإدارة',
                    style: TextStyle(
                      color: color.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: widget.selectedRole == 'Admin'
                    ? const Color(0x1569F0AE)
                    : const Color(0x15FFD740),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.selectedRole == 'Admin'
                      ? const Color(0x3069F0AE)
                      : const Color(0x30FFD740),
                ),
              ),
              child: Text(
                widget.selectedRole == 'Admin' ? 'فوري ✓' : 'مراجعة',
                style: TextStyle(
                  color: widget.selectedRole == 'Admin'
                      ? const Color(0xff69F0AE)
                      : const Color(0xffFFD740),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section title ──
  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0x1500BFFF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x3300BFFF)),
            ),
            child: Icon(icon, color: _accent, size: 15),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: _border)),
        ],
      ),
    );
  }

  // ── SSN field ──
  Widget _buildSsnField() {
    return _buildField(
      controller: _ssnController,
      label: 'رمز التحقق (SSN)',
      hint: 'أدخل الرمز المخصص لدورك',
      icon: Icons.vpn_key_outlined,
      validator: (v) => v == null || v.isEmpty ? 'رمز التحقق مطلوب' : null,
    );
  }

  // ── Doctor universities ──
  Widget _buildDoctorUniversities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            'اختر الجامعات التي تدرس بها',
            style: TextStyle(
              color: _textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: universities.keys.map((uni) {
            final isSelected = _selectedUniversities.contains(uni);
            return GestureDetector(
              onTap: () => setState(() {
                if (isSelected) {
                  _selectedUniversities.remove(uni);
                  _selectedFaculties.remove(uni);
                } else {
                  _selectedUniversities.add(uni);
                  _selectedFaculties[uni] = [];
                }
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0x2200BFFF) : _surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? _accent : _border,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.check_rounded,
                          color: _accent,
                          size: 13,
                        ),
                      ),
                    Text(
                      uni,
                      style: TextStyle(
                        color: isSelected ? _accent : _textSecondary,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        ..._selectedUniversities.map((uni) {
          final facs = universities[uni]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.subdirectory_arrow_right_rounded,
                      color: _accent,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'كليات $uni',
                        style: const TextStyle(
                          color: _accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: facs.map((fac) {
                  final isSelected = _selectedFaculties[uni]!.contains(fac);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (isSelected) {
                        _selectedFaculties[uni]!.remove(fac);
                      } else {
                        _selectedFaculties[uni]!.add(fac);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0x1500BFFF)
                            : const Color(0xff090F1C),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? _accent : _border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        fac,
                        style: TextStyle(
                          color: isSelected ? _accent : _textSecondary,
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
            ],
          );
        }),
      ],
    );
  }

  // ── Input decoration ──
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0x55AABBCC), fontSize: 13),
      prefixIcon: Icon(icon, color: _textSecondary, size: 18),
      suffixIcon: suffix,
      filled: true,
      fillColor: _surfaceLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xffFF5252)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xffFF5252), width: 1.5),
      ),
      errorStyle: const TextStyle(color: Color(0xffFF5252), fontSize: 11),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool readOnly = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    VoidCallback? onTap,
    void Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 7, right: 2),
            child: Text(
              label,
              style: const TextStyle(
                color: _textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            readOnly: readOnly,
            onTap: onTap,
            onChanged: onChanged,
            inputFormatters: inputFormatters,
            validator: validator,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: _inputDecoration(
              hint: hint,
              icon: icon,
              suffix: suffixIcon,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 7, right: 2),
            child: Text(
              label,
              style: const TextStyle(
                color: _textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: enabled ? 1.0 : 0.45,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: !enabled,
              child: DropdownButtonFormField<String>(
                value: value,
                validator: validator,
                dropdownColor: const Color(0xff0F1E30),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: _textSecondary,
                ),
                decoration: _inputDecoration(hint: hint, icon: icon),
                items: items
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStrength() {
    final strength = _passwordStrength;
    final labels = ['ضعيفة', 'مقبولة', 'جيدة', 'قوية'];
    final colors = [
      const Color(0xffFF5252),
      const Color(0xffFFB74D),
      const Color(0xffFFD740),
      const Color(0xff69F0AE),
    ];
    final idx = (strength - 1).clamp(0, 3);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: -4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'قوة كلمة المرور: ',
                style: TextStyle(color: _textSecondary, fontSize: 11),
              ),
              Text(
                labels[idx],
                style: TextStyle(
                  color: colors[idx],
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(4, (i) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                  height: 3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: i < strength ? colors[idx] : _border,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _toggleVisibility({
    required bool visible,
    required VoidCallback onTap,
  }) {
    return IconButton(
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: _textSecondary,
        size: 18,
      ),
      onPressed: onTap,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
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
        onPressed: _isLoading ? null : _registerUser,
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: _bg),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'إنشاء الحساب',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 17),
                ],
              ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'لديك حساب بالفعل؟ ',
          style: TextStyle(color: Color(0x66FFFFFF), fontSize: 13),
        ),
        GestureDetector(
          onTap: () => Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              pageBuilder: (_, animation, __) => const LoginScreen(),
              transitionsBuilder: (_, animation, __, child) =>
                  FadeTransition(opacity: animation, child: child),
              transitionDuration: const Duration(milliseconds: 400),
            ),
            (route) => false,
          ),
          child: const Text(
            'تسجيل الدخول',
            style: TextStyle(
              color: _accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Particle painter ──
class _RegParticlePainter extends CustomPainter {
  final double progress;
  static final List<_RgParticle> _particles = List.generate(
    28,
    (i) => _RgParticle(i),
  );

  const _RegParticlePainter(this.progress);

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
  bool shouldRepaint(_RegParticlePainter old) => old.progress != progress;
}

class _RgParticle {
  final double x;
  final double offset;
  final double radius;
  final double opacity;

  _RgParticle(int seed)
    : x = math.Random(seed * 4129).nextDouble(),
      offset = math.Random(seed * 4129 + 1).nextDouble(),
      radius = math.Random(seed * 4129 + 2).nextDouble() * 1.2 + 0.4,
      opacity = math.Random(seed * 4129 + 3).nextDouble() * 0.4 + 0.1;
}
