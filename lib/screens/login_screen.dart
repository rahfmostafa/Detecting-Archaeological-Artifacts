import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _showPass = false, _loading = false, _isArabic = true;
  final _api = ApiService();

  static const _gold  = Color(0xFFD4AF37);
  static const _dark  = Color(0xFF0A0A0A);
  static const _surf2 = Color(0xFF1C1C1C);

  final _ar = {
    'title': 'مرحباً بعودتك', 'sub': 'سجّل دخولك لاستكشاف التاريخ',
    'user': 'اسم المستخدم', 'pass': 'كلمة المرور',
    'forgot': 'نسيت كلمة المرور؟',
    'btn': 'تسجيل الدخول', 'guest': 'متابعة كزائر',
    'no': 'ليس لديك حساب؟', 'reg': 'إنشاء حساب جديد',
  };
  final _en = {
    'title': 'Welcome Back', 'sub': 'Log in to explore history',
    'user': 'Username', 'pass': 'Password',
    'forgot': 'Forgot Password?',
    'btn': 'Log In', 'guest': 'Continue as Guest',
    'no': "Don't have an account?", 'reg': 'Create Account',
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
  void dispose() { _ctrl.dispose(); _user.dispose(); _pass.dispose(); super.dispose(); }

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

  Future<void> _login() async {
    if (_user.text.trim().isEmpty || _pass.text.trim().isEmpty) {
      _snack(_isArabic ? 'يرجى إدخال البيانات كاملة' : 'Please fill all fields'); return;
    }
    setState(() => _loading = true);
    final result = await _api.login(username: _user.text.trim(), password: _pass.text.trim());
    setState(() => _loading = false);
    if (result.success) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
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
          Positioned(top: -100, left: -100,
            child: Container(width: 300, height: 300,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [_gold.withOpacity(.07), Colors.transparent])))),

          SafeArea(child: FadeTransition(opacity: _fade, child: SlideTransition(position: _slide,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // شريط علوي
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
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
                const SizedBox(height: 30),

                // أيقونة
                Container(
                  width: 72, height: 72,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [_gold.withOpacity(.2), _gold.withOpacity(.05)]),
                    border: Border.all(color: _gold.withOpacity(.3), width: 1.5)),
                  child: const Icon(Icons.vpn_key_rounded, color: _gold, size: 30)),

                Text(t['title']!, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                const SizedBox(height: 8),
                Text(t['sub']!, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(.45))),
                const SizedBox(height: 40),

                // حقل اسم المستخدم
                Container(
                  decoration: BoxDecoration(color: _surf2, borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(.06))),
                  child: TextField(controller: _user,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: t['user']!, hintStyle: TextStyle(color: Colors.white.withOpacity(.3), fontSize: 14),
                      prefixIcon: Icon(Icons.person_outline_rounded, color: _gold.withOpacity(.6), size: 20),
                      border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16)))),
                const SizedBox(height: 14),

                // حقل الباسورد
                Container(
                  decoration: BoxDecoration(color: _surf2, borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(.06))),
                  child: TextField(controller: _pass, obscureText: !_showPass,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: t['pass']!, hintStyle: TextStyle(color: Colors.white.withOpacity(.3), fontSize: 14),
                      prefixIcon: Icon(Icons.lock_outline_rounded, color: _gold.withOpacity(.6), size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(_showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.white.withOpacity(.3), size: 20),
                        onPressed: () => setState(() => _showPass = !_showPass)),
                      border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16)))),

                Align(alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(onPressed: () {},
                    child: Text(t['forgot']!, style: TextStyle(color: _gold.withOpacity(.7), fontSize: 13)))),
                const SizedBox(height: 20),

                // زر الدخول
                GestureDetector(
                  onTap: _loading ? null : _login,
                  child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: _loading ? null : const LinearGradient(
                        colors: [Color(0xFFD4AF37), Color(0xFFF0D060)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                      color: _loading ? _surf2 : null,
                      boxShadow: _loading ? null : [BoxShadow(color: _gold.withOpacity(.35), blurRadius: 20, offset: const Offset(0,8))]),
                    child: Center(child: _loading
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: _gold, strokeWidth: 2.5))
                      : Text(t['btn']!, style: const TextStyle(color: _dark, fontSize: 16, fontWeight: FontWeight.w800))))),
                const SizedBox(height: 14),

                // زر الزائر
                OutlinedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen())),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: _gold.withOpacity(.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: Text(t['guest']!, style: const TextStyle(color: _gold, fontWeight: FontWeight.w600))),
                const SizedBox(height: 32),

                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(t['no']!, style: TextStyle(color: Colors.white.withOpacity(.4), fontSize: 14)),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                    child: Text(t['reg']!, style: const TextStyle(color: _gold, fontWeight: FontWeight.bold, fontSize: 14))),
                ]),
              ]),
            ),
          ))),
        ]),
      ),
    );
  }
}
