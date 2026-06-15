import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  final bool isArabic;
  const HistoryScreen({super.key, required this.isArabic});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _dark = Color(0xFF070707); // لون أسود أعمق للفخامة
  static const _surf2 = Color(0xFF151515);

  final ApiService _api = ApiService();
  List<dynamic> _historyData = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final res = await _api.getSearchHistory();
      if (res['success'] == true) {
        setState(() {
          _historyData = res['history'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = widget.isArabic ? "فشل في جلب السجل" : "Failed to load history";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = widget.isArabic ? "حدث خطأ في الاتصال" : "Connection Error";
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
              left: widget.isArabic ? -100 : null,
              right: widget.isArabic ? null : -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _gold.withOpacity(0.12),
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
                              child: const Icon(Icons.history_rounded, color: _goldLight, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              widget.isArabic ? 'سجل الفحوصات' : 'Scan History',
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
                          widget.isArabic ? 'سجل اكتشافاتك الأثرية السابقة مع الذكاء الاصطناعي' : 'Your previous AI artifact discoveries',
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // خط ذهبي زخرفي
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

                  // ── قائمة السجل ──
                  Expanded(
                    child: _isLoading
                        ? _buildLoadingState()
                        : _error != null
                        ? _buildErrorState()
                        : _historyData.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: _historyData.length,
                      itemBuilder: (context, index) {
                        final item = _historyData[index];
                        final statueDetails = item['statue_details'] ?? {};
                        final titleAr = statueDetails['label_ar'] ?? 'غير معروف';
                        final titleEn = statueDetails['name'] ?? 'Unknown';
                        final conf = (item['confidence'] as num?)?.toStringAsFixed(1) ?? '0.0';
                        final imageUrl = item['image_url'];

                        // فورمات التاريخ
                        final dateStr = item['created_at'] ?? '';
                        final dateObj = DateTime.tryParse(dateStr);
                        final displayDate = dateObj != null
                            ? "${dateObj.year}-${dateObj.month.toString().padLeft(2, '0')}-${dateObj.day.toString().padLeft(2, '0')}"
                            : dateStr;

                        return _buildHistoryCard(
                          title: widget.isArabic ? titleAr : titleEn,
                          date: displayDate,
                          confidence: conf,
                          imageUrl: imageUrl,
                        );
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

  // ── تصميم كارت السجل الفخم ──
  Widget _buildHistoryCard({
    required String title,
    required String date,
    required String confidence,
    String? imageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1E1E1E),
            _surf2,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Row(
        children: [
          // ── الصورة مع حواف ناعمة ──
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _gold.withOpacity(0.2), width: 1.5),
              boxShadow: [
                BoxShadow(color: _gold.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: imageUrl != null
                  ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => _fallbackIcon(),
              )
                  : _fallbackIcon(),
            ),
          ),
          const SizedBox(width: 16),

          // ── النصوص والتفاصيل ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.calendar_month_rounded, color: Colors.white.withOpacity(0.4), size: 14),
                    const SizedBox(width: 6),
                    Text(
                      date,
                      style: GoogleFonts.cairo(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── شارة الدقة (Confidence Badge) بتصميم زجاجي ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: _gold.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _gold.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_rounded, color: _goldLight, size: 14),
                const SizedBox(width: 4),
                Text(
                  '$confidence%',
                  style: GoogleFonts.cairo(
                    color: _goldLight,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // أيقونة بديلة في حال عدم وجود صورة
  Widget _fallbackIcon() {
    return Container(
      color: _gold.withOpacity(0.05),
      child: const Icon(Icons.image_search_rounded, color: _gold, size: 28),
    );
  }

  // ── حالات التحميل والأخطاء ──
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: _gold, strokeWidth: 3),
          const SizedBox(height: 20),
          Text(
            widget.isArabic ? 'جاري استحضار السجل...' : 'Loading history...',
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
          Icon(Icons.history_rounded, color: _gold.withOpacity(0.3), size: 70),
          const SizedBox(height: 16),
          Text(
            widget.isArabic ? 'لم تقم بأي عمليات فحص بعد' : 'No previous scans found',
            style: GoogleFonts.cairo(color: Colors.white.withOpacity(0.5), fontSize: 16),
          ),
        ],
      ),
    );
  }
}