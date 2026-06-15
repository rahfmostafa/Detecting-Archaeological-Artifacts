import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _iconScale;
  late Animation<double> _textFade;
  late Animation<double> _lineFade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _iconScale = Tween<double>(begin: 0.4, end: 1.0).animate(CurvedAnimation(
      parent: _ctrl, curve: const Interval(0, .5, curve: Curves.elasticOut)));
    _textFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl, curve: const Interval(.4, .8, curve: Curves.easeOut)));
    _lineFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl, curve: const Interval(.65, 1, curve: Curves.easeOut)));
    _ctrl.forward();

    Future.delayed(const Duration(milliseconds: 2600), _navigate);
  }

  Future<void> _navigate() async {
    if (!mounted) return;
    // بنشوف لو الـ token موجود — لو موجود روح الهوم، لو لأ روح اللوجن
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => token != null ? const HomeScreen() : const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(children: [
        // خلفية دائرة ضوئية
        Center(child: Container(width: 320, height: 320,
          decoration: BoxDecoration(shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              const Color(0xFFD4AF37).withOpacity(.08), Colors.transparent])))),

        Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          // أيقونة
          ScaleTransition(scale: _iconScale,
            child: Container(width: 110, height: 110,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [const Color(0xFFD4AF37).withOpacity(.18), const Color(0xFFD4AF37).withOpacity(.04)]),
                border: Border.all(color: const Color(0xFFD4AF37).withOpacity(.4), width: 1.5)),
              child: const Icon(Icons.museum_rounded, size: 52, color: Color(0xFFD4AF37)))),
          const SizedBox(height: 28),

          // اسم التطبيق
          FadeTransition(opacity: _textFade, child: Column(children: [
            const Text('ARTIFACT AI',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white,
                letterSpacing: 5)),
            const SizedBox(height: 6),
            Text('اكتشف آثار مصر القديمة',
              style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(.4), letterSpacing: 1)),
          ])),
          const SizedBox(height: 40),

          // خط ذهبي متحرك
          FadeTransition(opacity: _lineFade,
            child: SizedBox(width: 60, child: LinearProgressIndicator(
              backgroundColor: Colors.white.withOpacity(.06),
              color: const Color(0xFFD4AF37),
              minHeight: 2))),
        ])),
      ]),
    );
  }
}
