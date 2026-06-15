import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class EgyptInfoScreen extends StatefulWidget {
  final bool isArabic;
  const EgyptInfoScreen({super.key, required this.isArabic});

  @override
  State<EgyptInfoScreen> createState() => _EgyptInfoScreenState();
}

class _EgyptInfoScreenState extends State<EgyptInfoScreen> {
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _dark = Color(0xFF070707); // لون أسود أعمق
  static const _surf2 = Color(0xFF151515);

  final ApiService _api = ApiService();
  List<dynamic> _landmarks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchLandmarks();
  }

  Future<void> _fetchLandmarks() async {
    try {
      final res = await _api.getLandmarks();
      if (res['success'] == true) {
        setState(() {
          _landmarks = res['landmarks'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = widget.isArabic ? "فشل في جلب البيانات" : "Failed to load data";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = widget.isArabic ? "تأكد من اتصالك بالإنترنت" : "Check your connection";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _dark,
        body: Stack(
          children: [
            // ── خلفية بإضاءة ذهبية ناعمة (Glow Effect) ──
            Positioned(
              top: -100,
              right: widget.isArabic ? -100 : null,
              left: widget.isArabic ? null : -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _gold.withOpacity(0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── شريط العنوان ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _gold.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _gold.withOpacity(0.3)),
                              ),
                              child: const Icon(Icons.auto_awesome_mosaic_rounded, color: _goldLight, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              widget.isArabic ? 'استكشف التاريخ' : 'Explore History',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.isArabic ? 'رحلة عبر أعظم معالم وحضارات مصر' : 'A journey through Egypt\'s greatest landmarks',
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // خط زخرفي صغير
                        Container(
                          width: 50,
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(colors: [_gold, _goldLight]),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── قائمة المعالم ──
                  Expanded(
                    child: _isLoading
                        ? _buildLoadingState()
                        : _error != null
                        ? _buildErrorState()
                        : _landmarks.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: _landmarks.length,
                      itemBuilder: (context, index) {
                        final place = _landmarks[index];
                        final images = place['images'] as List<dynamic>? ?? [];

                        return _buildLandmarkCard(place, images);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── تصميم كارت المعلم ──
  Widget _buildLandmarkCard(Map<String, dynamic> place, List<dynamic> images) {
    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1E1E1E),
            _surf2,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(
          children: [
            // ── قسم الصور (مع Slider وتدرج لوني للدمج) ──
            SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  images.isEmpty
                      ? Container(
                    color: _gold.withOpacity(0.05),
                    child: const Icon(Icons.account_balance_rounded, color: _gold, size: 60),
                  )
                      : _ImageCarousel(images: images),

                  // تدرج لوني سفلي لدمج الصورة مع الكارت بشكل ناعم
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 80,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            _surf2.withOpacity(0.8),
                            _surf2,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── قسم النصوص ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 5, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // شارة (Tag) صغيرة
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _gold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _gold.withOpacity(0.2)),
                    ),
                    child: Text(
                      widget.isArabic ? 'معلم تاريخي' : 'Historical Monument',
                      style: GoogleFonts.cairo(color: _goldLight, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // العنوان
                  Text(
                    widget.isArabic ? place['title_ar'] : place['title_en'],
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // الوصف
                  Text(
                    widget.isArabic ? place['desc_ar'] : place['desc_en'],
                    style: GoogleFonts.cairo(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14.5,
                      height: 1.8, // تحسين المسافة بين السطور للقراءة
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── حالات التحميل والأخطاء بتصميم أنيق ──
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: _gold, strokeWidth: 3),
          const SizedBox(height: 20),
          Text(
            widget.isArabic ? 'جاري استحضار التاريخ...' : 'Loading history...',
            style: GoogleFonts.cairo(color: _gold.withOpacity(0.7), fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.redAccent.withOpacity(0.8), size: 60),
          const SizedBox(height: 16),
          Text(_error!, style: GoogleFonts.cairo(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty_rounded, color: _gold.withOpacity(0.4), size: 60),
          const SizedBox(height: 16),
          Text(
            widget.isArabic ? 'لا توجد معالم مضافة بعد' : 'No landmarks added yet',
            style: GoogleFonts.cairo(color: Colors.white.withOpacity(0.5), fontSize: 16),
          ),
        ],
      ),
    );
  }
}

// ── ويدجت منفصلة لعمل الـ Slider (مع تأثيرات زجاجية) ──
class _ImageCarousel extends StatefulWidget {
  final List<dynamic> images;
  const _ImageCarousel({required this.images});

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          itemCount: widget.images.length,
          itemBuilder: (context, index) {
            return Image.network(
              widget.images[index]['image_url'],
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (c, e, s) => Container(
                  color: Colors.grey[900],
                  child: const Icon(Icons.broken_image, color: Colors.white54, size: 40)
              ),
            );
          },
        ),

        // سهم لليسار بتأثير زجاجي
        if (_currentIndex > 0)
          Positioned(
            left: 12,
            child: _arrowButton(Icons.arrow_back_ios_new_rounded, () {
              _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
            }),
          ),

        // سهم لليمين بتأثير زجاجي
        if (_currentIndex < widget.images.length - 1)
          Positioned(
            right: 12,
            child: _arrowButton(Icons.arrow_forward_ios_rounded, () {
              _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
            }),
          ),

        // نقاط صغيرة في الأسفل لمعرفة عدد الصور
        if (widget.images.length > 1)
          Positioned(
            bottom: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.images.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == index ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentIndex == index ? const Color(0xFFD4AF37) : Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: _currentIndex == index
                        ? [const BoxShadow(color: Color(0xFFD4AF37), blurRadius: 8)]
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // تصميم الزر الزجاجي (Glassmorphism)
  Widget _arrowButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}