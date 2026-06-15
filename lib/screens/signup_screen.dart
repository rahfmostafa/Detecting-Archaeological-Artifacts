import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  final _name  = TextEditingController();
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  final _conf  = TextEditingController();

  bool _showPass = false, _showConf = false, _loading = false, _isArabic = true;
  final _api = ApiService();

  static const _gold   = Color(0xFFD4AF37);
  static const _dark   = Color(0xFF0A0A0A);
  static const _surf   = Color(0xFF141414);
  static const _surf2  = Color(0xFF1C1C1C);

  final _ar = {
    'title': 'إنشاء حساب', 'sub': 'انضم لرحلة استكشاف التاريخ',
    'name': 'اسم المستخدم', 'email': 'البريد الإلكتروني',
    'pass': 'كلمة المرور', 'conf': 'تأكيد كلمة المرور',
    'btn': 'إنشاء الحساب', 'have': 'لديك حساب؟', 'login': 'تسجيل الدخول',
  };
  final _en = {
    'title': 'Create Account', 'sub': 'Join the journey of exploring history',
    'name': 'Username', 'email': 'Email Address',
    'pass': 'Password', 'conf': 'Confirm Password',
    'btn': 'Create Account', 'have': 'Already have an account?', 'login': 'Log In',
  };

  Map<String, String> get t => _isArabic ? _ar : _en;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, .12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); _name.dispose(); _email.dispose(); _pass.dispose(); _conf.dispose(); super.dispose(); }

  void _snack(String msg, {bool ok = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(ok ? Icons.check_circle_outline : Icons.error_outline, color: Colors.white, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
      ]),
      backgroundColor: ok ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _signUp() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty ||
        _pass.text.trim().isEmpty || _conf.text.trim().isEmpty) {
      _snack(_isArabic ? 'يرجى إدخال جميع البيانات' : 'Please fill all fields'); return;
    }
    if (_pass.text != _conf.text) {
      _snack(_isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match'); return;
    }
    setState(() => _loading = true);
    final result = await _api.register(
      username: _name.text.trim(), email: _email.text.trim(), password: _pass.text.trim());
    setState(() => _loading = false);
    if (result.success) {
      _snack(_isArabic ? '✅ تم إنشاء الحساب بنجاح!' : '✅ Account created!', ok: true);
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      // ✅ يوجّه للـ login بعد التسجيل
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      _snack(result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _dark,
        body: Stack(children: [
          // ── خلفية زخرفية ─────────────────────────────
          Positioned(top: -80, right: -80,
            child: Container(width: 260, height: 260,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [_gold.withOpacity(.08), Colors.transparent])))),
          Positioned(bottom: -60, left: -60,
            child: Container(width: 200, height: 200,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [_gold.withOpacity(.05), Colors.transparent])))),

          SafeArea(child: FadeTransition(opacity: _fade, child: SlideTransition(position: _slide,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // ── شريط علوي ──
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _gold, size: 20),
                    onPressed: () => Navigator.pop(context)),
                  GestureDetector(
                    onTap: () => setState(() => _isArabic = !_isArabic),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: _gold.withOpacity(.4)),
                        borderRadius: BorderRadius.circular(20)),
                      child: Text(_isArabic ? 'EN' : 'عربي',
                        style: const TextStyle(color: _gold, fontWeight: FontWeight.bold, fontSize: 13)))),
                ]),
                const SizedBox(height: 24),

                // ── أيقونة وعنوان ──
                Container(
                  width: 72, height: 72,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [_gold.withOpacity(.2), _gold.withOpacity(.05)]),
                    border: Border.all(color: _gold.withOpacity(.3), width: 1.5)),
                  child: const Icon(Icons.person_add_alt_1_rounded, color: _gold, size: 32)),

                Text(t['title']!, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                const SizedBox(height: 8),
                Text(t['sub']!, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(.45))),
                const SizedBox(height: 36),

                // ── حقول الإدخال ──
                _field(_name,  t['name']!,  Icons.person_outline_rounded),
                const SizedBox(height: 14),
                _field(_email, t['email']!, Icons.alternate_email_rounded, type: TextInputType.emailAddress),
                const SizedBox(height: 14),
                _passField(_pass, t['pass']!, _showPass, () => setState(() => _showPass = !_showPass)),
                const SizedBox(height: 14),
                _passField(_conf, t['conf']!, _showConf, () => setState(() => _showConf = !_showConf)),
                const SizedBox(height: 32),

                // ── زر التسجيل ──
                GestureDetector(
                  onTap: _loading ? null : _signUp,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: _loading ? null : const LinearGradient(
                        colors: [Color(0xFFD4AF37), Color(0xFFF0D060)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                      color: _loading ? _surf2 : null,
                      boxShadow: _loading ? null : [BoxShadow(color: _gold.withOpacity(.35), blurRadius: 20, offset: const Offset(0,8))]),
                    child: Center(child: _loading
                      ? const SizedBox(width: 24, height: 24,
                          child: CircularProgressIndicator(color: _gold, strokeWidth: 2.5))
                      : Text(t['btn']!, style: const TextStyle(color: _dark, fontSize: 16, fontWeight: FontWeight.w800))))),

                const SizedBox(height: 28),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(t['have']!, style: TextStyle(color: Colors.white.withOpacity(.4), fontSize: 14)),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: Text(t['login']!, style: const TextStyle(color: _gold, fontWeight: FontWeight.bold, fontSize: 14))),
                ]),
                const SizedBox(height: 20),
              ]),
            ),
          ))),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon, {TextInputType? type}) {
    return Container(
      decoration: BoxDecoration(color: _surf2, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(.06))),
      child: TextField(controller: c, keyboardType: type,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint, hintStyle: TextStyle(color: Colors.white.withOpacity(.3), fontSize: 14),
          prefixIcon: Icon(icon, color: _gold.withOpacity(.6), size: 20),
          border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16))));
  }

  Widget _passField(TextEditingController c, String hint, bool vis, VoidCallback toggle) {
    return Container(
      decoration: BoxDecoration(color: _surf2, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(.06))),
      child: TextField(controller: c, obscureText: !vis,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint, hintStyle: TextStyle(color: Colors.white.withOpacity(.3), fontSize: 14),
          prefixIcon: Icon(Icons.lock_outline_rounded, color: _gold.withOpacity(.6), size: 20),
          suffixIcon: IconButton(icon: Icon(vis ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.white.withOpacity(.3), size: 20), onPressed: toggle),
          border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16))));
  }
}
