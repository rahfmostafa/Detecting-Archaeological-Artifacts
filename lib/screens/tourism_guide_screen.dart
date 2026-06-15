import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
class TourismGuideScreen extends StatelessWidget {
  final bool isArabic;
  const TourismGuideScreen({super.key, required this.isArabic});

  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _dark = Color(0xFF070707);
  static const _surf2 = Color(0xFF1C1C1C);

  // ─── 1. حقائق سريعة ───
  static const List<Map<String, dynamic>> _quickFacts = [
    {'icon': Icons.location_city_rounded, 'ar': 'القاهرة', 'en': 'Cairo', 'title_ar': 'العاصمة', 'title_en': 'Capital'},
    {'icon': Icons.language_rounded, 'ar': 'العربية', 'en': 'Arabic', 'title_ar': 'اللغة', 'title_en': 'Language'},
    {'icon': Icons.payments_rounded, 'ar': 'الجنيه', 'en': 'EGP', 'title_ar': 'العملة', 'title_en': 'Currency'},
    {'icon': Icons.wb_sunny_rounded, 'ar': 'مشمس', 'en': 'Sunny', 'title_ar': 'الطقس', 'title_en': 'Weather'},
  ];

  // ─── 2. أشهر المدن السياحية (مع صور حقيقية - تدعم Local و Network) ───
  static const List<Map<String, dynamic>> _topCities = [
    {
      'image': 'assets/images/3.jpeg',
      'ar': 'القاهرة والجيزة', 'en': 'Cairo & Giza', 'desc_ar': 'الأهرامات والتاريخ', 'desc_en': 'Pyramids & History'
    },
    {
      'image': 'assets/images/4.jpg',
      'ar': 'لقصر وأسوان', 'en': 'Luxor & Aswan', 'desc_ar': 'أعظم متاحف مفتوحة', 'desc_en': 'Greatest Open Museums'
    },
    {
      'image': 'assets/images/redsea.webp',
      'ar': 'البحر الأحمر', 'en': 'Red Sea', 'desc_ar': 'غوص وشواطئ ساحرة', 'desc_en': 'Diving & Beaches'
    },
    {
      'image': 'assets/images/wahat.jpg',
      'ar': 'الواحات ', 'en': 'Oases', 'desc_ar': 'سفاري وطبيعة بكر', 'desc_en': 'Safari & Pure Nature'
    },
    {
      'image': 'assets/images/alex.jpg',
      'ar': 'الإسكندرية', 'en': 'Alexandria', 'desc_ar': 'عروس البحر المتوسط', 'desc_en': 'Bride of the Mediterranean'
    },
  ];

  // ─── 3. الأقسام التفصيلية والمحتوى الغني (تدعم Local و Network) ───
  static const List<Map<String, dynamic>> _guideSections = [
    {
      'image': 'https://images.unsplash.com/photo-1572252009286-268acec5ca0a?q=80&w=800&auto=format&fit=crop',
      'icon': Icons.volunteer_activism_rounded,
      'title_ar': 'أرض الضيافة (أم الدنيا)',
      'title_en': 'Land of Hospitality',
      'body_ar': 'مصر ليست مجرد وجهة سياحية، بل هي بيت لكل زائر. يُعرف الشعب المصري بحفاوة استقباله وكرمه الأصيل وابتسامته الدائمة. ستشعر بالألفة في شوارعها، حيث نعتبر الضيف جزءاً من العائلة، وتلك هي الروح الحقيقية لـ "أم الدنيا". رحلتك هنا ستكون مليئة بالترحيب الحار.',
      'body_en': 'Egypt is a home for every visitor. Egyptians are renowned for their warm hospitality, genuine generosity, and constant smiles. You will feel an immediate sense of belonging in its streets, where every guest is treated as family. Your journey here will be filled with warm welcomes.',
    },
    {
      'image': 'https://images.unsplash.com/photo-1599839619722-39751411ea63?q=80&w=800&auto=format&fit=crop',
      'icon': Icons.museum_rounded,
      'title_ar': 'كنوز التاريخ المفتوحة',
      'title_en': 'Open Historical Treasures',
      'body_ar': 'تمتلك مصر نسبة هائلة من آثار العالم المكتشفة. بدءاً من أهرامات الجيزة التي تقف شامخة متحدية الزمن، إلى وادي الملوك الغامض ومعابد الأقصر الكبرى. ولا ننسى القاهرة الفاطمية ومآذنها، والقاهرة القبطية بأديرتها العتيقة. كل حجر وكل شارع يروي قصة حضارة امتدت لآلاف السنين.',
      'body_en': 'Egypt holds a massive portion of the world\'s discovered antiquities. From the majestic Pyramids of Giza defying time, to the mysterious Valley of the Kings and Luxor\'s grand temples. Not to mention Fatimid Cairo with its minarets, and Coptic Cairo with its ancient monasteries. Every stone tells a story of a millennia-old civilization.',
    },
    {
      'image': 'assets/images/1.jpg', // صورة محلية
      'icon': Icons.directions_boat_filled_rounded,
      'title_ar': 'نهر النيل: شريان الحياة',
      'title_en': 'The Lifeline: River Nile',
      'body_ar': 'لا تكتمل زيارة مصر دون الاستمتاع بنهر النيل العظيم. أفضل طريقة لاستكشاف صعيد مصر هي عبر رحلة نيلية (Nile Cruise) فاخرة تمتد من الأقصر إلى أسوان. مشهد غروب الشمس الذهبي على ضفاف النيل مع المراكب الشراعية التقليدية (الفلوكة) يُعد من أجمل وأهدأ المناظر في العالم.',
      'body_en': 'A visit to Egypt is incomplete without experiencing the great Nile. The best way to explore Upper Egypt is via a luxurious Nile Cruise from Luxor to Aswan. The golden sunset view on the Nile banks with traditional Felucca boats is one of the most beautiful and serene sights globally.',
    },
    {
      'image': 'assets/images/s.webp',
      'icon': Icons.water_rounded,
      'title_ar': 'سحر الطبيعة والتنوع',
      'title_en': 'Magic of Nature',
      'body_ar': 'إلى جانب الآثار، تقدم مصر تنوعاً طبيعياً مذهلاً. شواطئ البحر الأحمر النقية والشعاب المرجانية نادرة الجمال في شرم الشيخ والغردقة ودهب، تجذب عشاق الغوص عالمياً. في حين تقدم الصحراء الغربية برمالها البيضاء وواحاتها الخضراء مثل (سيوة) تجربة سفاري استثنائية.',
      'body_en': 'Beyond monuments, Egypt offers stunning natural diversity. The crystal-clear Red Sea shores and rare coral reefs in Sharm El-Sheikh, Hurghada, and Dahab attract divers globally. Meanwhile, the Western Desert with its White Desert and green oases like Siwa offers an exceptional safari experience.',
    },
    {
      'image': 'assets/images/khan.webp',
      'icon': Icons.storefront_rounded,
      'title_ar': 'التسوق والثقافة المحلية',
      'title_en': 'Shopping & Local Culture',
      'body_ar': 'يعتبر التسوق في مصر مغامرة بحد ذاتها، خاصة في الأسواق التقليدية مثل (خان الخليلي) في قلب القاهرة المعزية. يمكنك شراء المشغولات اليدوية النحاسية والفضية، البرديات، التوابل العطرية، والسجاد اليدوي الملون، وسط أجواء تفاعلية وروح شرقية لن تجدها في أي مكان آخر.',
      'body_en': 'Shopping in Egypt is an adventure in itself, especially in traditional markets like Khan el-Khalili in the heart of Cairo. You can buy handmade copper and silver crafts, papyrus, aromatic spices, and colorful handmade carpets, amid an interactive atmosphere and oriental spirit found nowhere else.',
    },
    {
      'image': 'assets/images/sewa.jpg',
      'icon': Icons.spa_rounded,
      'title_ar': 'السياحة العلاجية والاستشفاء',
      'title_en': 'Wellness & Medical Tourism',
      'body_ar': 'تُعرف مصر بمناخها الجاف المعتدل الذي يساهم في علاج الكثير من الأمراض. تتميز مناطق مثل (سفاجا) و(الواحات البحرية) و(عيون موسى) برمالها السوداء والمياه الكبريتية الحارة والعيون الطبيعية التي يقصدها آلاف الزوار سنوياً للاستشفاء وتجديد الحيوية والنشاط.',
      'body_en': 'Egypt is known for its moderate dry climate which aids in healing many conditions. Areas like Safaga, Bahariya Oasis, and Moses Springs feature black sands, hot sulfur water, and natural springs visited by thousands annually for wellness, healing, and rejuvenation.',
    },
  ];

  // דالة مساعدة لتوحيد شكل الخط ليكون أنيق ومقروء جداً
  TextStyle _customTextStyle({
    required Color color,
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    double height = 1.2,
  }) {
    return GoogleFonts.cairo( // 👈 استخدمنا خط كايرو هنا
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: 0.3,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _dark,

        // ─── Navbar شفاف يندمج مع الهيدر ───
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ),

        // ─── Body ───
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── الهيدر الكبير بالصورة ───
              _buildImageHeroSection(),

              // ─── حقائق سريعة ───
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _quickFacts.map((fact) => _buildQuickFactItem(fact)).toList(),
                ),
              ),

              // ─── أشهر المدن (كروت مصورة) ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  isArabic ? 'أبرز الوجهات السياحية' : 'Top Destinations',
                  style: _customTextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _topCities.length,
                  itemBuilder: (context, index) => _buildCityImageCard(_topCities[index]),
                ),
              ),
              const SizedBox(height: 36),

              // ─── المقالات والتفاصيل (كروت كبيرة مصورة) ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  isArabic ? 'لماذا تزور مصر؟' : 'Why Visit Egypt?',
                  style: _customTextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 16),

              ..._guideSections.map((section) => _buildDetailImageCard(section)),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ─── 1. تصميم الهيدر الرئيسي مع صورة الأهرامات ───
  Widget _buildImageHeroSection() {
    return SizedBox(
      height: 380,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // الصورة الخلفية
          Image.network(
            'https://images.unsplash.com/photo-1539667468225-eebb663053e6?q=80&w=1000&auto=format&fit=crop',
            fit: BoxFit.cover,
          ),
          // تدرج لوني عشان الكلام يكون واضح
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.6),
                  _dark,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
          // النصوص في الهيدر
          Positioned(
            bottom: 30,
            left: 24,
            right: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _gold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _gold.withOpacity(0.5)),
                  ),
                  child: Text(
                    isArabic ? 'دليل السائح' : 'Tourist Guide',
                    style: _customTextStyle(color: _goldLight, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isArabic ? 'اكتشف سحر وتاريخ\nأعظم حضارات الأرض' : 'Discover the Magic &\nHistory of Egypt',
                  style: _customTextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 2. تصميم أيقونات الحقائق السريعة ───
  Widget _buildQuickFactItem(Map<String, dynamic> fact) {
    return Column(
      children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
            color: _surf2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
          ),
          child: Icon(fact['icon'], color: _gold, size: 28),
        ),
        const SizedBox(height: 12),
        Text(
          isArabic ? fact['title_ar'] : fact['title_en'],
          style: _customTextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          isArabic ? fact['ar'] : fact['en'],
          style: _customTextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ─── 3. تصميم كروت المدن مع الصور كخلفية ───
  Widget _buildCityImageCard(Map<String, dynamic> city) {
    final String imagePath = city['image'];
    final bool isLocal = imagePath.startsWith('assets/');

    return Container(
      width: 140,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ✅ التحقق هنا لعرض الصورة المحلية أو رابط الإنترنت للمدن
            isLocal
                ? Image.asset(imagePath, fit: BoxFit.cover)
                : Image.network(imagePath, fit: BoxFit.cover),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? city['ar'] : city['en'],
                    style: _customTextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isArabic ? city['desc_ar'] : city['desc_en'],
                    style: _customTextStyle(color: _goldLight.withOpacity(0.9), fontSize: 11, fontWeight: FontWeight.w600),
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── 4. تصميم المقالات (كارت يحتوي على صورة بارزة ثم نص) ───
  Widget _buildDetailImageCard(Map<String, dynamic> section) {
    final String imagePath = section['image'];
    final bool isLocal = imagePath.startsWith('assets/');

    return Container(
      margin: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
      decoration: BoxDecoration(
        color: _surf2,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الجزء العلوي: الصورة
          SizedBox(
            height: 180,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              // ✅ التحقق هنا لعرض الصورة المحلية أو رابط الإنترنت للمقالات
              child: isLocal
                  ? Image.asset(imagePath, fit: BoxFit.cover)
                  : Image.network(imagePath, fit: BoxFit.cover),
            ),
          ),

          // الجزء السفلي: النص والمعلومات
          Padding(
            padding: const EdgeInsets.all(24),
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
                      ),
                      child: Icon(section['icon'], color: _gold, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        isArabic ? section['title_ar'] : section['title_en'],
                        style: _customTextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic ? section['body_ar'] : section['body_en'],
                  style: _customTextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 15,
                    height: 1.8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}