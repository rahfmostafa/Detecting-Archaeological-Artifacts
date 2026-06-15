import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ResultScreen extends StatefulWidget {
  final File image;
  final Map<String, dynamic> apiData;

  const ResultScreen({super.key, required this.image, required this.apiData});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  bool _isArabic = true;

  static const _gold = Color(0xFFD4AF37);
  static const _goldL = Color(0xFFF0D060);
  static const _dark = Color(0xFF070708);
  static const _surf = Color(0xFF151515);

  Map<String, dynamic> get _statueData => widget.apiData['data'] ?? {};
  double get _confidence => (widget.apiData['confidence'] as num?)?.toDouble() ?? 0;
  String get _label => widget.apiData['label'] ?? '';

  String get _nameAr => _statueData['label_ar'] ?? _label;
  String get _era => _statueData['era'] ?? '—';
  String get _museum => _statueData['museum'] ?? '—';
  String get _descAr => _statueData['description'] ?? '—';

  // قواميس الترجمة لتنظيف الكود
  final _ar = {
    'title': 'نتيجة الفحص',
    'era': 'العصر التاريخي',
    'location': 'موقع العرض',
    'desc': 'النبذة التاريخية والأثرية',
    'scan_new': 'فحص قطعة أثرية جديدة',
    'lang': 'English'
  };
  final _en = {
    'title': 'Scan Result',
    'era': 'Historical Era',
    'location': 'Location',
    'desc': 'Historical Overview',
    'scan_new': 'Scan New Artifact',
    'lang': 'عربي'
  };

  Map<String, String> get t => _isArabic ? _ar : _en;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 850));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutQuint));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _isArabic ? _nameAr : _label;

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _dark,

        // ─── شريط التنقل العلوي (Navbar) ───
        appBar: AppBar(
          backgroundColor: _dark,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t['title']!,
            style: GoogleFonts.cairo(color: _gold, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
          actions: [
            TextButton(
              onPressed: () => setState(() => _isArabic = !_isArabic),
              child: Text(
                t['lang']!,
                style: GoogleFonts.cairo(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ),

        // ─── محتوى الصفحة ───
        body: FadeTransition(
          opacity: _fade,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: SlideTransition(
              position: _slide,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ─── إطار الصورة المرفوعة (Featured Image) ───
                  Center(
                    child: Container(
                      height: 320,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: _gold.withOpacity(0.2), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: _gold.withOpacity(0.08), blurRadius: 25, offset: const Offset(0, 10))
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(widget.image, fit: BoxFit.cover),

                            // تدرج لوني أسفل الصورة لجعل الشارات مقروءة
                            Positioned(
                              bottom: 0, left: 0, right: 0, height: 120,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                                  ),
                                ),
                              ),
                            ),

                            // شارة الدقة العائمة على الصورة
                            Positioned(
                              top: 16, right: 16,
                              child: _confidenceBadge(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ─── اسم القطعة الأثرية ───
                  Text(
                    name,
                    style: GoogleFonts.cairo(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.3,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ─── كارت المعلومات الأساسية (العصر والمتحف) ───
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _surf,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))
                      ],
                    ),
                    child: Column(
                      children: [
                        _infoRow(Icons.hourglass_empty_rounded, t['era']!, _era),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Divider(color: Colors.white.withOpacity(0.06), height: 1),
                        ),
                        _infoRow(Icons.account_balance_rounded, t['location']!, _museum),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ─── كارت النبذة التاريخية ───
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _surf,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: _gold.withOpacity(0.1), shape: BoxShape.circle),
                              child: const Icon(Icons.auto_stories_rounded, color: _gold, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              t['desc']!,
                              style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _descAr,
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 15,
                            height: 1.8,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ─── زر فحص قطعة جديدة ───
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 62,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [_gold, _goldL],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(color: _gold.withOpacity(0.3), blurRadius: 20, spreadRadius: 1, offset: const Offset(0, 8))
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.qr_code_scanner_rounded, color: _dark, size: 22),
                          const SizedBox(width: 12),
                          Text(
                            t['scan_new']!,
                            style: GoogleFonts.cairo(color: _dark, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── تصميم شارة نسبة الذكاء الاصطناعي ───
  Widget _confidenceBadge() {
    final pct = _confidence.toStringAsFixed(1);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          color: Colors.black.withOpacity(0.4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_rounded, color: _goldL, size: 16),
              const SizedBox(width: 6),
              Text('$pct%', style: GoogleFonts.cairo(color: _goldL, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── تصميم صفوف المعلومات (العصر والمكان) ───
  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _gold.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withOpacity(0.15)),
          ),
          child: Icon(icon, color: _gold, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.cairo(color: Colors.white.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}