import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final bool isArabic;
  final String? username;
  final int historyCount;
  final VoidCallback onLogout;
  final VoidCallback onLangToggle;

  const ProfileScreen({
    super.key,
    required this.isArabic,
    this.username,
    required this.historyCount,
    required this.onLogout,
    required this.onLangToggle,
  });

  static const _gold = Color(0xFFD4AF37);
  static const _dark = Color(0xFF0A0A0A);
  static const _surf2 = Color(0xFF1C1C1C);

  @override
  Widget build(BuildContext context) {
    final isGuest = username == null;
    final name = isGuest ? (isArabic ? 'زائر' : 'Guest') : username!;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _dark,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // ── صورة البروفايل ──
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [_gold.withOpacity(0.3), _gold.withOpacity(0.05)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: _gold, width: 2),
                      boxShadow: [
                        BoxShadow(color: _gold.withOpacity(0.2), blurRadius: 20, spreadRadius: 2)
                      ],
                    ),
                    child: const Icon(Icons.person_rounded, color: _gold, size: 50),
                  ),
                ),
                const SizedBox(height: 16),

                // ── اسم المستخدم ──
                Text(
                  name,
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic ? 'مستكشف آثار' : 'Artifact Explorer',
                  style: TextStyle(color: _gold.withOpacity(0.8), fontSize: 14),
                ),
                const SizedBox(height: 30),

                // ── إحصائيات سريعة ──
                Row(
                  children: [
                    Expanded(child: _statCard(isArabic ? 'الفحوصات' : 'Scans', historyCount.toString(), Icons.document_scanner_rounded)),
                    const SizedBox(width: 16),
                    Expanded(child: _statCard(isArabic ? 'الشارات' : 'Badges', '3', Icons.military_tech_rounded)),
                  ],
                ),
                const SizedBox(height: 40),

                // ── قائمة الإعدادات ──
                _settingsTile(
                    icon: Icons.language_rounded,
                    title: isArabic ? 'تغيير اللغة (English)' : 'Change Language (عربي)',
                    onTap: onLangToggle
                ),
                if (!isGuest)
                  _settingsTile(
                      icon: Icons.edit_rounded,
                      title: isArabic ? 'تعديل البيانات' : 'Edit Profile',
                      onTap: () {}
                  ),
                _settingsTile(
                    icon: Icons.info_outline_rounded,
                    title: isArabic ? 'عن التطبيق' : 'About App',
                    onTap: () {}
                ),

                const SizedBox(height: 20),
                // ── زر تسجيل الخروج / الدخول ──
                GestureDetector(
                  onTap: onLogout,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(isGuest ? Icons.login_rounded : Icons.logout_rounded, color: Colors.redAccent, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          isGuest
                              ? (isArabic ? 'تسجيل الدخول' : 'Log In')
                              : (isArabic ? 'تسجيل الخروج' : 'Log Out'),
                          style: const TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: _surf2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Icon(icon, color: _gold.withOpacity(0.7), size: 26),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
        ],
      ),
    );
  }

  Widget _settingsTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: _surf2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.03)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.7), size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withOpacity(0.3), size: 14),
          ],
        ),
      ),
    );
  }
}