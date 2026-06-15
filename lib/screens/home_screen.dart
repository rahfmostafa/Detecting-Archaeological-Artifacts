import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'result_screen.dart';
import 'login_screen.dart';
import 'egypt_info_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'tourism_guide_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  File? _image;
  final _picker = ImagePicker();
  bool _analyzing = false, _isArabic = true;
  String? _username;
  int _historyCount = 0;

  int _currentIndex = 0; // للتحكم في شريط التنقل السفلي

  late AnimationController _mainCtrl, _scanCtrl, _pulseCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _pulse;

  final _api = ApiService();

  static const _gold  = Color(0xFFD4AF37);
  static const _goldL = Color(0xFFF0D060);
  static const _dark  = Color(0xFF0A0A0A);
  static const _surf  = Color(0xFF141414);
  static const _surf2 = Color(0xFF1C1C1C);

  final _ar = {
    'sub': 'دع الذكاء الاصطناعي يقرأ لك التاريخ',
    'placeholder': 'أدرج صورة للتمثال أو الجدارية',
    'analyzing': 'جاري التحليل...',
    'camera': 'الكاميرا', 'gallery': 'المعرض',
    'analyze': 'تحليل القطعة الأثرية',
    'scans': 'عملية بحث', 'guest': 'زائر',
    'logout': 'تسجيل الخروج', 'login': 'تسجيل الدخول',
    'history_btn': 'السجل',
    'nav_scan': 'فحص',
    'nav_explore': 'المعالم',
    'nav_guide': 'السياحة',
    'nav_history': 'السجل',
    'nav_profile': 'حسابي',
  };
  final _en = {
    'sub': 'Let AI Read History For You',
    'placeholder': 'Insert Statue or Mural Image',
    'analyzing': 'Analyzing...',
    'camera': 'Camera', 'gallery': 'Gallery',
    'analyze': 'Analyze Artifact',
    'scans': 'Scans', 'guest': 'Guest',
    'logout': 'Log Out', 'login': 'Log In',
    'history_btn': 'History',
    'nav_scan': 'Scan',
    'nav_explore': 'Explore',
    'nav_guide': 'Guide',
    'nav_history': 'History',
    'nav_profile': 'Profile',
  };
  Map<String, String> get t => _isArabic ? _ar : _en;

  // دالة مساعدة لضمان استخدام الخط
  TextStyle _cairoStyle({double? fontSize, FontWeight? fontWeight, Color? color, double? letterSpacing}) {
    return GoogleFonts.cairo(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  @override
  void initState() {
    super.initState();
    _mainCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _scanCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);

    _fade = CurvedAnimation(parent: _mainCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, .1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _mainCtrl, curve: Curves.easeOutCubic));
    _pulse = Tween<double>(begin: .94, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _mainCtrl.forward();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('username');
    setState(() => _username = name);
    if (name != null) {
      final r = await _api.getProfile();
      if (r.success && mounted) {
        setState(() => _historyCount = r.data?['history_count'] ?? 0);
      }
    }
  }

  @override
  void dispose() {
    _mainCtrl.dispose(); _scanCtrl.dispose(); _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource src) async {
    try {
      final f = await _picker.pickImage(source: src, imageQuality: 85);
      if (f != null) setState(() => _image = File(f.path));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_isArabic ? 'تعذّر فتح المصدر' : 'Could not open source', style: _cairoStyle()),
            backgroundColor: const Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16)));
      }
    }
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    final loggedIn = await _api.isLoggedIn();
    if (!loggedIn) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isArabic ? 'يجب تسجيل الدخول أولاً' : 'Please log in first', style: _cairoStyle()),
          backgroundColor: const Color(0xFFC62828),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          action: SnackBarAction(
              label: _isArabic ? 'دخول' : 'Login', textColor: _gold,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())))));
      return;
    }

    setState(() => _analyzing = true);
    final result = await _api.predictStatue(_image!);
    setState(() => _analyzing = false);

    if (!mounted) return;
    if (result.success && result.data != null) {
      setState(() => _historyCount++);
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => ResultScreen(image: _image!, apiData: result.data!)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.search_off_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(result.message, style: _cairoStyle(color: Colors.white))),
          ]),
          backgroundColor: const Color(0xFF333333),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16)));
    }
  }

  Future<void> _logout() async {
    await _api.clearSession();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Widget _buildScanBody(Size size, bool isLoggedIn) {
    return SingleChildScrollView(physics: const BouncingScrollPhysics(),
      child: Column(children: [
        SlideTransition(position: _slide,
            child: SizedBox(
              height: size.height * .36,
              width: double.infinity,
              child: Stack(fit: StackFit.expand, children: [
                Image.asset('assets/images/HOME.png', fit: BoxFit.cover),
                Container(decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(.55), Colors.black.withOpacity(.3), _dark],
                        stops: const [0, .55, 1]))),
                SafeArea(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      if (isLoggedIn)
                        _profileChip()
                      else
                        GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                            child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                    color: Colors.black45,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: _gold.withOpacity(.4))),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  const Icon(Icons.login_rounded, color: _gold, size: 16),
                                  const SizedBox(width: 6),
                                  Text(t['login']!, style: _cairoStyle(color: _gold, fontWeight: FontWeight.bold, fontSize: 13)),
                                ]))),

                      Row(children: [
                        GestureDetector(
                            onTap: () => setState(() => _isArabic = !_isArabic),
                            child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: Colors.black38,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white.withOpacity(.15))),
                                child: Text(_isArabic ? 'EN' : 'عربي',
                                    style: _cairoStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))),
                        const SizedBox(width: 8),
                        if (isLoggedIn)
                          GestureDetector(
                              onTap: _logout,
                              child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: Colors.black38,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white.withOpacity(.15))),
                                  child: Icon(Icons.logout_rounded, color: Colors.white.withOpacity(.6), size: 18))),
                      ]),
                    ]),

                    const Spacer(),
                    Text('ARTIFACT  AI',
                        style: _cairoStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 4,
                        )),
                    const SizedBox(height: 8),
                    Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _gold.withOpacity(.25))),
                        child: Text(t['sub']!, textAlign: TextAlign.center,
                            style: _cairoStyle(fontSize: 13, color: _goldL.withOpacity(.9), fontWeight: FontWeight.bold))),
                    const SizedBox(height: 18),
                  ]),
                )),
              ]),
            )),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SlideTransition(position: _slide,
            child: GestureDetector(
              onTap: _analyzing ? null : () => _pick(ImageSource.gallery),
              child: AnimatedBuilder(animation: _pulse,
                builder: (_, child) => Transform.scale(
                    scale: _image == null ? _pulse.value : 1.0, child: child),
                child: Container(
                  height: size.height * .38,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: _surf,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                          color: _image != null ? _gold.withOpacity(.7) : _gold.withOpacity(.15), width: 1.5),
                      boxShadow: [BoxShadow(
                          color: _gold.withOpacity(_image != null ? .12 : .04),
                          blurRadius: 30, spreadRadius: 2, offset: const Offset(0, 10))]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Stack(alignment: Alignment.center, children: [
                      if (_image == null)
                        Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(shape: BoxShape.circle,
                                  color: _gold.withOpacity(.05),
                                  border: Border.all(color: _gold.withOpacity(.2))),
                              child: const Icon(Icons.image_search_rounded, size: 46, color: _gold)),
                          const SizedBox(height: 18),
                          Text(t['placeholder']!,
                              style: _cairoStyle(color: Colors.white.withOpacity(.4), fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Text(_isArabic ? 'اضغط لاختيار من الجهاز' : 'Tap to pick from device',
                              style: _cairoStyle(color: _gold.withOpacity(.5), fontSize: 13)),
                        ])
                      else
                        Image.file(_image!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),

                      if (_analyzing) ...[
                        BackdropFilter(filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                            child: Container(color: Colors.black.withOpacity(.5))),
                        AnimatedBuilder(animation: _scanCtrl,
                            builder: (_, __) => Positioned(
                                top: _scanCtrl.value * (size.height * .38),
                                left: 0, right: 0,
                                child: Container(height: 2, decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [
                                      Colors.transparent, _gold, _goldL, _gold, Colors.transparent]),
                                    boxShadow: const [BoxShadow(color: _gold, blurRadius: 12, spreadRadius: 3)])))),
                        Container(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            decoration: BoxDecoration(
                                color: Colors.black.withOpacity(.8),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _gold.withOpacity(.5))),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(color: _gold, strokeWidth: 2)),
                              const SizedBox(width: 14),
                              Text(t['analyzing']!, style: _cairoStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ])),
                      ],
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SlideTransition(position: _slide,
                child: Row(children: [
                  Expanded(child: _actionBtn(Icons.camera_alt_rounded, t['camera']!,
                      onTap: _analyzing ? null : () => _pick(ImageSource.camera))),
                  const SizedBox(width: 12),
                  Expanded(child: _actionBtn(Icons.photo_library_rounded, t['gallery']!,
                      onTap: _analyzing ? null : () => _pick(ImageSource.gallery))),
                ]))),

        const SizedBox(height: 16),

        AnimatedSize(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          child: _image == null || _analyzing
              ? const SizedBox.shrink()
              : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                  onTap: _analyze,
                  child: Container(
                      height: 62,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                              colors: [Color(0xFFD4AF37), Color(0xFFF0D060)],
                              begin: Alignment.topLeft, end: Alignment.bottomRight),
                          boxShadow: [BoxShadow(color: _gold.withOpacity(.4), blurRadius: 20, spreadRadius: 2, offset: const Offset(0,8))]),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.auto_awesome_rounded, color: _dark, size: 24),
                        const SizedBox(width: 12),
                        Text(t['analyze']!, style: _cairoStyle(color: _dark, fontSize: 17, fontWeight: FontWeight.w900)),
                      ])))),
        ),

        const SizedBox(height: 40),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLoggedIn = _username != null;

    final List<Widget> _pages = [
      _buildScanBody(size, isLoggedIn),            // 0
      EgyptInfoScreen(isArabic: _isArabic),        // 1
      TourismGuideScreen(isArabic: _isArabic),     // 2
      HistoryScreen(key: UniqueKey(), isArabic: _isArabic), // 3
      ProfileScreen(                               // 4
        isArabic: _isArabic,
        username: _username,
        historyCount: _historyCount,
        onLogout: _logout,
        onLangToggle: () {
          setState(() {
            _isArabic = !_isArabic;
          });
        },
      ),
    ];

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _dark,
        body: FadeTransition(opacity: _fade, child: _pages[_currentIndex]),

        // ── شريط التنقل السفلي الفاخر (5 أيقونات مرتبة) ──
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: _surf,
            border: Border(top: BorderSide(color: _gold.withOpacity(0.15), width: 1)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -5))
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            backgroundColor: Colors.transparent,
            type: BottomNavigationBarType.fixed, // لحل مشكلة اختفاء النصوص
            elevation: 0,
            selectedItemColor: _gold,
            unselectedItemColor: Colors.white.withOpacity(0.4),
            selectedFontSize: 13,
            unselectedFontSize: 11,
            selectedLabelStyle: _cairoStyle(fontWeight: FontWeight.w900),
            unselectedLabelStyle: _cairoStyle(fontWeight: FontWeight.w600),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.document_scanner_rounded),
                label: t['nav_scan']!,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.account_balance_rounded),
                label: t['nav_explore']!,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.travel_explore_rounded),
                label: t['nav_guide']!,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.history_rounded),
                label: t['nav_history']!,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                label: t['nav_profile']!,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileChip() {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _gold.withOpacity(.3))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 28, height: 28,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [_gold.withOpacity(.3), _gold.withOpacity(.1)]),
                  border: Border.all(color: _gold.withOpacity(.5))),
              child: const Icon(Icons.person_rounded, color: _gold, size: 16)),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_username!, style: _cairoStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            Text('$_historyCount ${t['scans']!}',
                style: _cairoStyle(color: _gold.withOpacity(.7), fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ]));
  }

  Widget _actionBtn(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
                color: _surf2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(.07))),
            child: Column(children: [
              Icon(icon, color: _gold, size: 26),
              const SizedBox(height: 6),
              Text(label, style: _cairoStyle(color: Colors.white.withOpacity(.85), fontWeight: FontWeight.w600, fontSize: 14)),
            ])));
  }
}