import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:barberpro/core/widgets/shimmer_effects.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class LandingHomeScreen extends StatefulWidget {
  const LandingHomeScreen({super.key});

  @override
  State<LandingHomeScreen> createState() => _LandingHomeScreenState();
}

class _LandingHomeScreenState extends State<LandingHomeScreen>
    with TickerProviderStateMixin {
  int _langIndex = 0; // 0=uz, 1=ru, 2=en
  DateTime _now = DateTime.now();
  Timer? _clock;

  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;
  late AnimationController _particleCtrl;
  late AnimationController _shimmerCtrl;

  final _langs = ['UZ', 'RU', 'EN'];

  // Content per language
  final _hero = [
    ['Sartaroshga Navbatsiz Yoziling', 'Vaqtingizni tejang. Top mutaxassislarni toping.\nAI yordamida o\'z uslubingizni yarating.'],
    ['Запишитесь к барберу без очереди', 'Экономьте время. Найдите лучших мастеров.\nСоздайте свой стиль с помощью ИИ.'],
    ['Book a Barber Without Waiting', 'Save time. Find top specialists.\nCreate your own style with AI.'],
  ];
  final _features = [
    [
      ['Online Navbat', 'Sartaroshga qo\'ng\'iroq qilmasdan, ilova orqali yoziling.'],
      ['AI Stilist', 'Sun\'iy intellekt yordamida o\'zingizga mos uslubni toping.'],
      ['Reyting Tizimi', 'Eng yaxshi ustalar va real mijozlar izohlarini ko\'ring.'],
      ['O\'z Uslubingiz', 'Soch turmaklarini kamerangiz orqali sinab ko\'ring.'],
    ],
    [
      ['Онлайн запись', 'Запишитесь через приложение без звонков барберу.'],
      ['ИИ Стилист', 'Найдите идеальную стрижку с помощью искусственного интеллекта.'],
      ['Система рейтинга', 'Смотрите лучших мастеров и отзывы реальных клиентов.'],
      ['Ваш стиль', 'Примерьте стрижки через камеру телефона.'],
    ],
    [
      ['Online Booking', 'Book via the app without calling the barber.'],
      ['AI Stylist', 'Find the perfect hairstyle with Artificial Intelligence.'],
      ['Rating System', 'See the best masters and reviews from real clients.'],
      ['Your Own Style', 'Try hairstyles through your phone camera.'],
    ],
  ];
  final _demoLabel = ['Demo Ilovani Sinash', 'Попробовать демо', 'Try Demo App'];
  final _playLabel = ['Google Play\'dan Yuklash', 'Скачать в Google Play', 'Download on Google Play'];
  final _privacyLabel = ['Maxfiylik', 'Конфиденциальность', 'Privacy'];
  final _termsLabel = ['Foydalanish Shartlari', 'Условия использования', 'Terms of Service'];
  final _deleteLabel = ['Hisobni O\'chirish', 'Удалить аккаунт', 'Delete Account'];
  final _whyLabel = ['Nega aynan BarberPro?', 'Почему BarberPro?', 'Why BarberPro?'];
  final _footerRights = ['Barcha huquqlar himoyalangan.', 'Все права защищены.', 'All rights reserved.'];

  final _stats = [
    [
      ['10K+', 'Buyurtmalar'],
      ['500+', 'Sartaroshlar'],
      ['15+', 'Shaharlar'],
      ['4.9', "O'rtacha reyting"],
    ],
    [
      ['10K+', 'Записей'],
      ['500+', 'Барберов'],
      ['15+', 'Городов'],
      ['4.9', 'Средний рейтинг'],
    ],
    [
      ['10K+', 'Bookings'],
      ['500+', 'Barbers'],
      ['15+', 'Cities'],
      ['4.9', 'Avg rating'],
    ],
  ];

  final _howTitle = ['Qanday ishlaydi?', 'Как это работает?', 'How it works'];
  final _howSteps = [
    [
      ["Ro'yxatdan o'ting", 'Telefon raqamingiz orqali bir necha soniyada kiring.'],
      ['Sartaroshni tanlang', "Yaqin atrofdagi top ustalarni reyting bo'yicha toping."],
      ['Navbat oling', "Bo'sh vaqtni tanlang va tasdiqlang — tamom!"],
    ],
    [
      ['Зарегистрируйтесь', 'Войдите за секунды по номеру телефона.'],
      ['Выберите барбера', 'Найдите лучших мастеров рядом по рейтингу.'],
      ['Запишитесь', 'Выберите свободное время и подтвердите — готово!'],
    ],
    [
      ['Sign up', 'Log in within seconds using your phone number.'],
      ['Choose a barber', 'Find top-rated masters near you.'],
      ['Book a slot', 'Pick a free time and confirm — done!'],
    ],
  ];

  final _barberTitle = ['Sartaroshmisiz?', 'Вы барбер?', 'Are you a barber?'];
  final _barberSubtitle = [
    "Mijozlaringizni ko'paytiring, jadvalingizni boshqaring va daromadingizni oshiring.",
    'Увеличьте число клиентов, управляйте расписанием и доходом.',
    'Grow your clients, manage your schedule and boost your income.',
  ];
  final _barberBenefits = [
    ['Avtomatik navbat boshqaruvi', 'Mijoz bazasi va statistika', 'Daromad hisob-kitobi'],
    ['Автоматическое управление записями', 'База клиентов и статистика', 'Учёт доходов'],
    ['Automatic booking management', 'Client base & statistics', 'Income tracking'],
  ];
  final _barberCta = ['Sartarosh sifatida boshlash', 'Начать как барбер', 'Start as a barber'];

  final _reviewsTitle = ['Mijozlar fikri', 'Отзывы', 'What people say'];
  final _reviews = [
    [
      ['Jasur', 'Mijoz', "Endi sartaroshga qo'ng'iroq qilmayman — hammasi ilovada. Juda qulay!"],
      ['Aziz', 'Sartarosh', "Jadvalim to'lib ketdi. Mijozlar o'zlari yozilishadi."],
      ['Karimberdi', 'Mijoz', 'AI stilist menga juda mos soch turmagini tavsiya qildi.'],
    ],
    [
      ['Жасур', 'Клиент', 'Больше не звоню барберу — всё в приложении. Очень удобно!'],
      ['Азиз', 'Барбер', 'Моё расписание заполнено. Клиенты записываются сами.'],
      ['Karimberdi', 'Клиент', 'ИИ-стилист подобрал мне идеальную причёску.'],
    ],
    [
      ['Jasur', 'Client', 'I no longer call the barber — everything is in the app. So convenient!'],
      ['Aziz', 'Barber', 'My schedule is full. Clients book themselves.'],
      ['Karimberdi', 'Client', 'The AI stylist suggested a hairstyle that suits me perfectly.'],
    ],
  ];

  final _faqTitle = ["Ko'p so'raladigan savollar", 'Частые вопросы', 'Frequently asked questions'];
  final _faq = [
    [
      ['Ilova pullikmi?', "Yo'q, mijozlar uchun ilova mutlaqo bepul."],
      ["Qanday to'lov qilaman?", "To'lovni sartaroshga joyida naqd yoki karta orqali amalga oshirasiz."],
      ['Navbatni bekor qila olamanmi?', 'Ha, istalgan vaqtda ilova orqali bekor qilishingiz mumkin.'],
      ['AI stilist qanday ishlaydi?', 'Rasmingizni yuklang — AI yuzingizga mos uslublarni tavsiya qiladi.'],
    ],
    [
      ['Приложение платное?', 'Нет, для клиентов оно полностью бесплатно.'],
      ['Как оплачивать?', 'Оплата производится барберу на месте — наличными или картой.'],
      ['Можно отменить запись?', 'Да, вы можете отменить запись в любое время в приложении.'],
      ['Как работает ИИ-стилист?', 'Загрузите фото — ИИ подберёт подходящие вам стрижки.'],
    ],
    [
      ['Is the app paid?', 'No, the app is completely free for clients.'],
      ['How do I pay?', 'You pay the barber on-site, in cash or by card.'],
      ['Can I cancel a booking?', 'Yes, you can cancel anytime in the app.'],
      ['How does the AI stylist work?', 'Upload your photo — the AI suggests styles that suit you.'],
    ],
  ];

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    _floatCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -14.0, end: 14.0).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );

    _glowCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _particleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 20))
      ..repeat();

    _shimmerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _floatCtrl.dispose();
    _glowCtrl.dispose();
    _particleCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 960;
    final l = _langIndex;

    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(isDesktop, l),
      body: Stack(
        children: [
          // Animated background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleCtrl,
              builder: (_, __) => CustomPaint(
                painter: _ParticlePainter(_particleCtrl.value),
              ),
            ),
          ),
          // Glitter accents over the hero
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.9,
            child: const GlitterOverlay(count: 30, color: Color(0xFFE8C76A)),
          ),
          // Content
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(isDesktop, l, size),
                _buildStats(isDesktop, l),
                _buildFeatures(isDesktop, l),
                _buildHowItWorks(isDesktop, l),
                _buildForBarbers(isDesktop, l),
                _buildTestimonials(isDesktop, l),
                _buildFaq(isDesktop, l),
                _buildCtaSection(isDesktop, l),
                _buildFooter(l),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDesktop, int l) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              border: const Border(
                bottom: BorderSide(color: Colors.white12, width: 0.5),
              ),
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4A843).withOpacity(0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset('assets/images/icon.png', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFD4A843), Color(0xFFFFE17B), Color(0xFFD4A843)],
            ).createShader(bounds),
            child: Text(
              'BarberPro',
              style: GoogleFonts.cinzel(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ),
        ],
      ),
      actions: [
        _LangButton(
          langs: _langs,
          selected: _langIndex,
          onTap: (i) => setState(() => _langIndex = i),
        ),
        if (isDesktop) ...[
          _NavTextBtn(
            label: _privacyLabel[l],
            onTap: () => Navigator.pushNamed(context, '/privacy'),
          ),
          _NavTextBtn(
            label: _deleteLabel[l],
            onTap: () => Navigator.pushNamed(context, '/delete-account'),
            color: Colors.redAccent,
          ),
        ] else
          PopupMenuButton<int>(
            icon: const Icon(Icons.menu, color: Colors.white),
            color: const Color(0xFF1A1A2E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 0,
                onTap: () => Navigator.pushNamed(context, '/privacy'),
                child: Text(_privacyLabel[l], style: const TextStyle(color: Colors.white70)),
              ),
              PopupMenuItem(
                value: 1,
                onTap: () => Navigator.pushNamed(context, '/delete-account'),
                child: Text(_deleteLabel[l], style: const TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHero(bool isDesktop, int l, Size size) {
    return Container(
      constraints: BoxConstraints(minHeight: isDesktop ? 780 : 700),
      padding: EdgeInsets.only(
        top: isDesktop ? 100 : 90,
        bottom: 60,
        left: isDesktop ? 60 : 24,
        right: isDesktop ? 60 : 24,
      ),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: _buildHeroText(l, isDesktop)),
                const SizedBox(width: 60),
                Expanded(flex: 4, child: _buildPhoneSection()),
              ],
            )
          : Column(
              children: [
                _buildHeroText(l, isDesktop),
                const SizedBox(height: 50),
                _buildPhoneSection(),
              ],
            ),
    );
  }

  Widget _buildHeroText(int l, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFD4A843).withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFD4A843).withOpacity(0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFD4A843), size: 14),
              const SizedBox(width: 6),
              Text(
                'AI-Powered · O\'zbekiston #1',
                style: GoogleFonts.manrope(
                  color: const Color(0xFFD4A843),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _hero[l][0],
          style: GoogleFonts.manrope(
            fontSize: isDesktop ? 56 : 36,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.1,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _hero[l][1],
          style: GoogleFonts.manrope(
            fontSize: isDesktop ? 18 : 15,
            color: Colors.white60,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 40),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _GlassButton(
              label: _demoLabel[l],
              icon: Icons.play_circle_outline_rounded,
              isPrimary: true,
              shimmerCtrl: _shimmerCtrl,
              onTap: () => Navigator.pushNamed(context, '/demo'),
            ),
            _GlassButton(
              label: _playLabel[l],
              icon: Icons.android_rounded,
              isPrimary: false,
              shimmerCtrl: _shimmerCtrl,
              onTap: () => _launch('https://play.google.com/store/apps/details?id=com.arzucoder.barberpro'),
            ),
          ],
        ),
        const SizedBox(height: 32),
        // Stats row
        Row(
          children: [
            _StatChip(label: '10K+', sublabel: l == 0 ? 'Foydalanuvchi' : l == 1 ? 'Пользователей' : 'Users'),
            const SizedBox(width: 24),
            _StatChip(label: '500+', sublabel: l == 0 ? 'Sartarosh' : l == 1 ? 'Барберов' : 'Barbers'),
            const SizedBox(width: 24),
            _StatChip(label: '4.9★', sublabel: l == 0 ? 'Reyting' : l == 1 ? 'Рейтинг' : 'Rating'),
          ],
        ),
      ],
    );
  }

  Widget _buildPhoneSection() {
    return Center(
      child: AnimatedBuilder(
        animation: _floatAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, _floatAnim.value),
          child: child,
        ),
        child: AnimatedBuilder(
          animation: _glowAnim,
          builder: (_, child) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(44),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withOpacity(0.3 * _glowAnim.value),
                  blurRadius: 60,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: const Color(0xFFD4A843).withOpacity(0.15 * _glowAnim.value),
                  blurRadius: 80,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: child,
          ),
          child: _Phone3DMockup(now: _now),
        ),
      ),
    );
  }

  Widget _buildFeatures(bool isDesktop, int l) {
    final feats = _features[l];
    final icons = [
      Icons.calendar_month_outlined,
      Icons.auto_awesome_outlined,
      Icons.star_outline_rounded,
      Icons.face_retouching_natural_outlined,
    ];
    final gradients = [
      [const Color(0xFF3B82F6), const Color(0xFF8B5CF6)],
      [const Color(0xFF8B5CF6), const Color(0xFFEC4899)],
      [const Color(0xFFD4A843), const Color(0xFFFF9500)],
      [const Color(0xFF34C759), const Color(0xFF3B82F6)],
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 80,
        horizontal: isDesktop ? 60 : 24,
      ),
      child: Column(
        children: [
          Text(
            _whyLabel[l],
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: isDesktop ? 40 : 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Container(width: 60, height: 3, decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFD4A843), Color(0xFF8B5CF6)]),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          )),
          const SizedBox(height: 60),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: List.generate(
              feats.length,
              (i) => _FeatureGlassCard(
                icon: icons[i],
                gradient: gradients[i],
                title: feats[i][0],
                description: feats[i][1],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, bool isDesktop) {
    return Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: isDesktop ? 40 : 28,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 60,
          height: 3,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFD4A843), Color(0xFF8B5CF6)]),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ],
    );
  }

  Widget _buildStats(bool isDesktop, int l) {
    final stats = _stats[l];
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isDesktop ? 60 : 20),
      padding: EdgeInsets.symmetric(vertical: isDesktop ? 36 : 28, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.06), Colors.white.withOpacity(0.02)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runSpacing: 24,
        children: List.generate(stats.length, (i) {
          return SizedBox(
            width: isDesktop ? 200 : 150,
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [Color(0xFFD4A843), Color(0xFFE8C76A)],
                  ).createShader(b),
                  child: Text(
                    stats[i][0],
                    style: GoogleFonts.manrope(
                      fontSize: isDesktop ? 44 : 34,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  stats[i][1],
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHowItWorks(bool isDesktop, int l) {
    final steps = _howSteps[l];
    final icons = [Icons.person_add_alt_1_rounded, Icons.search_rounded, Icons.event_available_rounded];
    return Container(
      padding: EdgeInsets.symmetric(vertical: 80, horizontal: isDesktop ? 60 : 24),
      child: Column(
        children: [
          _sectionTitle(_howTitle[l], isDesktop),
          const SizedBox(height: 56),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: List.generate(steps.length, (i) {
              return _StepCard(
                step: i + 1,
                icon: icons[i],
                title: steps[i][0],
                description: steps[i][1],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildForBarbers(bool isDesktop, int l) {
    final benefits = _barberBenefits[l];
    final content = Column(
      crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF34C759).withOpacity(0.14),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF34C759).withOpacity(0.4)),
          ),
          child: const Text('BARBER PRO',
              style: TextStyle(color: Color(0xFF34C759), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.5)),
        ),
        const SizedBox(height: 20),
        Text(
          _barberTitle[l],
          textAlign: isDesktop ? TextAlign.start : TextAlign.center,
          style: GoogleFonts.manrope(fontSize: isDesktop ? 38 : 28, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        const SizedBox(height: 14),
        Text(
          _barberSubtitle[l],
          textAlign: isDesktop ? TextAlign.start : TextAlign.center,
          style: const TextStyle(color: Colors.white60, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 28),
        ...benefits.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0xFF34C759), Color(0xFF3B82F6)]),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(b, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 16),
        _GlassButton(
          label: _barberCta[l],
          icon: Icons.arrow_forward_rounded,
          isPrimary: true,
          shimmerCtrl: _shimmerCtrl,
          onTap: () => _launch('https://play.google.com/store/apps/details?id=com.arzucoder.barberpro'),
        ),
      ],
    );

    final art = Container(
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF143421), Color(0xFF0D1A2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: const Center(
        child: Icon(Icons.content_cut_rounded, size: 96, color: Color(0xFF34C759)),
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(vertical: 60, horizontal: isDesktop ? 60 : 24),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: content),
                const SizedBox(width: 48),
                Expanded(child: art),
              ],
            )
          : Column(children: [content, const SizedBox(height: 32), art]),
    );
  }

  Widget _buildTestimonials(bool isDesktop, int l) {
    final reviews = _reviews[l];
    return Container(
      padding: EdgeInsets.symmetric(vertical: 70, horizontal: isDesktop ? 60 : 24),
      child: Column(
        children: [
          _sectionTitle(_reviewsTitle[l], isDesktop),
          const SizedBox(height: 56),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: List.generate(reviews.length, (i) {
              return _ReviewCard(
                name: reviews[i][0],
                role: reviews[i][1],
                text: reviews[i][2],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFaq(bool isDesktop, int l) {
    final faq = _faq[l];
    return Container(
      padding: EdgeInsets.symmetric(vertical: 70, horizontal: isDesktop ? 60 : 24),
      child: Column(
        children: [
          _sectionTitle(_faqTitle[l], isDesktop),
          const SizedBox(height: 48),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: List.generate(faq.length, (i) {
                  return _FaqItem(question: faq[i][0], answer: faq[i][1]);
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaSection(bool isDesktop, int l) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isDesktop ? 60 : 24),
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A3E), Color(0xFF0D0D1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Column(
            children: [
              const Icon(Icons.rocket_launch_rounded, color: Color(0xFFD4A843), size: 48),
              const SizedBox(height: 20),
              Text(
                l == 0 ? 'Hoziroq boshlang!' : l == 1 ? 'Начните прямо сейчас!' : 'Get Started Now!',
                style: GoogleFonts.manrope(
                  fontSize: isDesktop ? 36 : 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l == 0
                    ? 'Demo ilovani sinab ko\'ring yoki Google Play\'dan yuklab oling'
                    : l == 1
                        ? 'Попробуйте демо или скачайте в Google Play'
                        : 'Try the demo app or download from Google Play',
                style: const TextStyle(color: Colors.white54, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _GlassButton(
                    label: _demoLabel[l],
                    icon: Icons.play_circle_outline_rounded,
                    isPrimary: true,
                    shimmerCtrl: _shimmerCtrl,
                    onTap: () => Navigator.pushNamed(context, '/demo'),
                  ),
                  _GlassButton(
                    label: _playLabel[l],
                    icon: Icons.android_rounded,
                    isPrimary: false,
                    shimmerCtrl: _shimmerCtrl,
                    onTap: () => _launch('https://play.google.com/store/apps/details?id=com.arzucoder.barberpro'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(int l) {
    return Container(
      margin: const EdgeInsets.only(top: 80),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white12, width: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset('assets/images/icon.png', width: 28, height: 28, fit: BoxFit.cover),
              ),
              const SizedBox(width: 8),
              Text(
                'BarberPro',
                style: GoogleFonts.cinzel(color: const Color(0xFFD4A843), fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '© 2026 BarberPro. ${_footerRights[l]}',
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _FooterLink(label: _privacyLabel[l], onTap: () => Navigator.pushNamed(context, '/privacy')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('·', style: TextStyle(color: Colors.white24)),
              ),
              _FooterLink(label: _termsLabel[l], onTap: () => Navigator.pushNamed(context, '/terms')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('·', style: TextStyle(color: Colors.white24)),
              ),
              _FooterLink(label: _deleteLabel[l], onTap: () => Navigator.pushNamed(context, '/delete-account'), color: Colors.redAccent.withOpacity(0.7)),
            ],
          ),
          const SizedBox(height: 24),
          // Powered by
          GestureDetector(
            onTap: () => _launch('https://arzucoder.uz'),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Powered by ', style: TextStyle(color: Colors.white24, fontSize: 12)),
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                    ).createShader(b),
                    child: const Text(
                      'ARZUCODER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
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
}

// ─── 3D Phone Mockup ──────────────────────────────────────────────────────────

class _Phone3DMockup extends StatelessWidget {
  final DateTime now;
  const _Phone3DMockup({required this.now});

  @override
  Widget build(BuildContext context) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateY(-0.08),
      alignment: Alignment.center,
      child: _PhoneFrame(now: now),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  final DateTime now;
  const _PhoneFrame({required this.now});

  @override
  Widget build(BuildContext context) {
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final sec = now.second.toString().padLeft(2, '0');
    final dateStr = DateFormat('EEE, d MMM').format(now);

    return Container(
      width: 270,
      height: 550,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(42),
        color: const Color(0xFF0A0A0F),
        border: Border.all(color: Colors.white.withOpacity(0.18), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), blurRadius: 30, offset: Offset(10, 20)),
          BoxShadow(color: Color(0x22FFFFFF), blurRadius: 1, offset: Offset(-1, -1)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Stack(
          children: [
            // Gradient background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0D0D1A), Color(0xFF050508)],
                ),
              ),
            ),

            // Content
            Column(
              children: [
                // Status bar
                Container(
                  height: 44,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$time:$sec', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      const Row(children: [
                        Icon(Icons.signal_cellular_4_bar, color: Colors.white, size: 12),
                        SizedBox(width: 3),
                        Icon(Icons.wifi, color: Colors.white, size: 12),
                        SizedBox(width: 3),
                        Icon(Icons.battery_5_bar, color: Colors.white, size: 12),
                      ]),
                    ],
                  ),
                ),

                // App header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Salom, Alisher 👋',
                              style: TextStyle(color: Colors.white54, fontSize: 10)),
                          const Text('Top mutaxassislar',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFD4A843), Color(0xFFE8C76A)],
                          ),
                        ),
                        child: const Icon(Icons.person_rounded, color: Colors.black, size: 18),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Column(
                      children: [
                        // Live Clock Card
                        _PhoneClockCard(time: time, dateStr: dateStr, now: now),
                        const SizedBox(height: 10),
                        // Barber cards
                        _PhoneBarberCard(
                          name: 'Jasur Umarov',
                          rating: 4.9,
                          specialty: 'Fade & Skin',
                          available: true,
                        ),
                        const SizedBox(height: 6),
                        _PhoneBarberCard(
                          name: 'Sardor Aliyev',
                          rating: 4.8,
                          specialty: 'Classic & Pompadour',
                          available: false,
                        ),
                        const SizedBox(height: 10),
                        // AI Card
                        _PhoneAiCard(),
                      ],
                    ),
                  ),
                ),

                // Bottom nav
                _PhoneBottomNav(),
              ],
            ),

            // Notch (Dynamic Island style)
            Positioned(
              top: 4,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 90,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0F),
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneClockCard extends StatelessWidget {
  final String time;
  final String dateStr;
  final DateTime now;
  const _PhoneClockCard({required this.time, required this.dateStr, required this.now});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(time,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
              Text(dateStr,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.7), fontSize: 11)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Bugun',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 6),
              const Text('3 ta band',
                  style: TextStyle(color: Colors.white70, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhoneBarberCard extends StatelessWidget {
  final String name;
  final double rating;
  final String specialty;
  final bool available;
  const _PhoneBarberCard({
    required this.name,
    required this.rating,
    required this.specialty,
    required this.available,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: available
                    ? [const Color(0xFFD4A843), const Color(0xFFE8C76A)]
                    : [const Color(0xFF3B82F6), const Color(0xFF8B5CF6)],
              ),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.black, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                Text(specialty,
                    style: const TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFD4A843), size: 12),
                  const SizedBox(width: 2),
                  Text(rating.toString(),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: available
                      ? const Color(0xFF34C759).withOpacity(0.2)
                      : Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  available ? 'Bo\'sh' : 'Band',
                  style: TextStyle(
                    color: available ? const Color(0xFF34C759) : Colors.white38,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhoneAiCard extends StatelessWidget {
  const _PhoneAiCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B5CF6).withOpacity(0.15),
            const Color(0xFF3B82F6).withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Stilist',
                    style: TextStyle(
                        color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                Text('O\'z uslubingizni yarating',
                    style: TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Sinash',
                style: TextStyle(
                    color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _PhoneBottomNav extends StatelessWidget {
  const _PhoneBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D1A),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              _PhoneNavItem(icon: Icons.home_rounded, active: true),
              _PhoneNavItem(icon: Icons.map_outlined),
              const Expanded(child: SizedBox()),
              _PhoneNavItem(icon: Icons.calendar_today_rounded),
              _PhoneNavItem(icon: Icons.person_outline_rounded),
            ],
          ),
          Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
                ),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneNavItem extends StatelessWidget {
  final IconData icon;
  final bool active;
  const _PhoneNavItem({required this.icon, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Icon(
        icon,
        size: 20,
        color: active ? const Color(0xFFD4A843) : Colors.white30,
      ),
    );
  }
}

// ─── Particle Painter ─────────────────────────────────────────────────────────

class _ParticlePainter extends CustomPainter {
  final double progress;
  static final _rnd = Random(42);
  static final _particles = List.generate(60, (i) => [
    _rnd.nextDouble(), // x
    _rnd.nextDouble(), // y
    _rnd.nextDouble() * 0.006 + 0.001, // speed
    _rnd.nextDouble() * 2 + 1, // size
    _rnd.nextDouble(), // phase
  ]);

  const _ParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final y = (p[1] + progress * p[2]) % 1.0;
      final x = p[0];
      final phase = p[4];
      final wobble = sin((progress * 6.28 + phase * 6.28)) * 0.02;
      final px = (x + wobble) * size.width;
      final py = y * size.height;
      final sz = p[3];

      // Purple/blue glow
      final isBlue = x > 0.5;
      final color = isBlue
          ? const Color(0xFF3B82F6).withOpacity(0.25)
          : const Color(0xFF8B5CF6).withOpacity(0.25);
      canvas.drawCircle(Offset(px, py), sz, Paint()..color = color..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}

// ─── Reusable Widgets ─────────────────────────────────────────────────────────

class _LangButton extends StatelessWidget {
  final List<String> langs;
  final int selected;
  final ValueChanged<int> onTap;
  const _LangButton({required this.langs, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(langs.length, (i) {
          final isSelected = i == selected;
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFD4A843) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                langs[i],
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavTextBtn extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _NavTextBtn({required this.label, required this.onTap, this.color});

  @override
  State<_NavTextBtn> createState() => _NavTextBtnState();
}

class _NavTextBtnState extends State<_NavTextBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: TextStyle(
              color: _hovered
                  ? (widget.color ?? Colors.white)
                  : (widget.color ?? Colors.white).withOpacity(0.55),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

class _GlassButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final AnimationController shimmerCtrl;
  final VoidCallback onTap;
  const _GlassButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.shimmerCtrl,
    required this.onTap,
  });

  @override
  State<_GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<_GlassButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : (_hovered ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 150),
          child: widget.isPrimary
              ? AnimatedBuilder(
                  animation: widget.shimmerCtrl,
                  builder: (_, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: const [Color(0xFFD4A843), Color(0xFFFFE17B), Color(0xFFD4A843)],
                          stops: [
                            0.0,
                            (widget.shimmerCtrl.value).clamp(0.0, 1.0),
                            1.0,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: _hovered
                            ? [BoxShadow(color: const Color(0xFFD4A843).withOpacity(0.4), blurRadius: 20)]
                            : [],
                      ),
                      child: child,
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 20, color: Colors.black),
                      const SizedBox(width: 8),
                      Text(widget.label,
                          style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(_hovered ? 0.12 : 0.07),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.15)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(widget.icon, size: 20, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(widget.label,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String sublabel;
  const _StatChip({required this.label, required this.sublabel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        Text(sublabel,
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }
}

class _FeatureGlassCard extends StatefulWidget {
  final IconData icon;
  final List<Color> gradient;
  final String title;
  final String description;
  const _FeatureGlassCard({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.description,
  });

  @override
  State<_FeatureGlassCard> createState() => _FeatureGlassCardState();
}

class _FeatureGlassCardState extends State<_FeatureGlassCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 280,
        transform: _hovered ? (Matrix4.identity()..translate(0.0, -8.0)) : Matrix4.identity(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(_hovered ? 0.08 : 0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _hovered
                      ? widget.gradient[0].withOpacity(0.5)
                      : Colors.white.withOpacity(0.08),
                  width: _hovered ? 1.5 : 1,
                ),
                boxShadow: _hovered
                    ? [BoxShadow(color: widget.gradient[0].withOpacity(0.2), blurRadius: 30)]
                    : [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: widget.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 20),
                  Text(widget.title,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text(widget.description,
                      style: const TextStyle(
                          color: Colors.white54, height: 1.5, fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _FooterLink({required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Text(label,
            style: TextStyle(
                color: color ?? Colors.white38, fontSize: 12)),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final int step;
  final IconData icon;
  final String title;
  final String description;
  const _StepCard({
    required this.step,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFD4A843), Color(0xFF8B5CF6)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(icon, color: Colors.white, size: 26),
                    ),
                    const Spacer(),
                    Text(
                      '0$step',
                      style: GoogleFonts.manrope(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text(description,
                    style: const TextStyle(color: Colors.white54, height: 1.5, fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String name;
  final String role;
  final String text;
  const _ReviewCard({required this.name, required this.role, required this.text});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: List.generate(
                    5,
                    (_) => const Icon(Icons.star_rounded, color: Color(0xFFD4A843), size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  text,
                  style: const TextStyle(color: Colors.white70, height: 1.55, fontSize: 15),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)]),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        Text(role, style: const TextStyle(color: Colors.white38, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  final String question;
  final String answer;
  const _FaqItem({required this.question, required this.answer});

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(_open ? 0.06 : 0.035),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _open ? const Color(0xFFD4A843).withOpacity(0.4) : Colors.white.withOpacity(0.08),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.question,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 12),
                          AnimatedRotation(
                            turns: _open ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFD4A843)),
                          ),
                        ],
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Text(
                            widget.answer,
                            style: const TextStyle(color: Colors.white54, height: 1.55, fontSize: 14.5),
                          ),
                        ),
                        crossFadeState: _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
