import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:vibration/vibration.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0D14),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MasbahatAlNoorApp());
}

class AppColors {
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF3D97D);
  static const Color goldDark = Color(0xFF9E7B1C);
  static const Color bgDark = Color(0xFF0A0D14);
  static const Color surfaceDark = Color(0xFF131926);
  static const Color surfaceCard = Color(0xFF182030);
  static const Color textPrimary = Color(0xFFF8F6F0);
  static const Color textSecondary = Color(0xFFA7B0C0);
  static const Color successGreen = Color(0xFF2E9E6B);
}

class TasbihMaterial {
  final String id;
  final String name;
  final Color beadHighlight;
  final Color beadBase;
  final Color beadShadow;
  final Color bgTop;
  final Color bgBottom;
  final bool hasWoodGrain;

  const TasbihMaterial({
    required this.id,
    required this.name,
    required this.beadHighlight,
    required this.beadBase,
    required this.beadShadow,
    required this.bgTop,
    required this.bgBottom,
    this.hasWoodGrain = false,
  });
}

const List<TasbihMaterial> kTasbihMaterials = [
  TasbihMaterial(
    id: 'oud',
    name: 'خشب العود',
    beadHighlight: Color(0xFFD68D58),
    beadBase: Color(0xFF8C4A22),
    beadShadow: Color(0xFF3E1D0A),
    bgTop: Color(0xFF1C1410),
    bgBottom: Color(0xFF080A0F),
    hasWoodGrain: true,
  ),
  TasbihMaterial(
    id: 'amber',
    name: 'كهرمان',
    beadHighlight: Color(0xFFFFE28A),
    beadBase: Color(0xFFD49B27),
    beadShadow: Color(0xFF704804),
    bgTop: Color(0xFF1B160B),
    bgBottom: Color(0xFF080A0F),
  ),
  TasbihMaterial(
    id: 'pearl',
    name: 'لؤلؤ',
    beadHighlight: Color(0xFFFFFFFF),
    beadBase: Color(0xFFE2DDD5),
    beadShadow: Color(0xFF9E988E),
    bgTop: Color(0xFF141A28),
    bgBottom: Color(0xFF080A0F),
  ),
  TasbihMaterial(
    id: 'agate',
    name: 'عقيق أخضر',
    beadHighlight: Color(0xFF5CE09B),
    beadBase: Color(0xFF147D50),
    beadShadow: Color(0xFF073B24),
    bgTop: Color(0xFF0C1C16),
    bgBottom: Color(0xFF070A0E),
  ),
];

class DhikrItem {
  final String id;
  final String text;
  final String virtue;
  final int targetCount;
  int remainingCount;

  DhikrItem({
    required this.id,
    required this.text,
    required this.virtue,
    required this.targetCount,
    int? remainingCount,
  }) : remainingCount = remainingCount ?? targetCount;
}

class MasbahatAlNoorApp extends StatelessWidget {
  const MasbahatAlNoorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مسبحة النور',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgDark,
        primaryColor: AppColors.gold,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.gold,
          secondary: AppColors.goldLight,
          surface: AppColors.surfaceDark,
          onPrimary: AppColors.bgDark,
          onSurface: AppColors.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.gold,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.bgDark;
            }
            return AppColors.textSecondary;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.gold;
            }
            return AppColors.surfaceCard;
          }),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF0E131E),
          selectedItemColor: AppColors.gold,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 12,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}

// ============================================================================
// شاشة الترحيب (Splash Screen) - 3 ثوانٍ
// ============================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();

    _navTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const MainShell(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [
                  Color(0xFF1A2233),
                  Color(0xFF0A0D14),
                ],
              ),
            ),
          ),
          CustomPaint(
            painter: IslamicPatternPainter(
              color: AppColors.gold.withValues(alpha: 0.08),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.85,
                colors: [
                  Colors.transparent,
                  AppColors.bgDark.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 136,
                      height: 136,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.gold.withValues(alpha: 0.25),
                            AppColors.surfaceCard.withValues(alpha: 0.9),
                          ],
                        ),
                        border: Border.all(color: AppColors.gold, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.28),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: _SplashLogoPainter(),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'مسبحة النور',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Text(
                        '﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.31;
    const count = 18;

    final ringPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(center, radius, ringPaint);

    for (int i = 0; i < count; i++) {
      final angle = (i * 2 * math.pi / count) - (math.pi / 2);
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final beadRadius = i == 0 ? 6.2 : 4.5;
      final paint = Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
        ).createShader(Rect.fromCircle(center: pos, radius: beadRadius));
      canvas.drawCircle(pos, beadRadius, paint);
    }

    final tasselPaint = Paint()..color = AppColors.gold;
    final path = Path()
      ..moveTo(center.dx - 2.5, center.dy + radius + 4)
      ..lineTo(center.dx + 2.5, center.dy + radius + 4)
      ..lineTo(center.dx + 5, center.dy + radius + 16)
      ..lineTo(center.dx, center.dy + radius + 20)
      ..lineTo(center.dx - 5, center.dy + radius + 16)
      ..close();
    canvas.drawPath(path, tasselPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// مولد صوت النقرة المدمج بصيغة WAV (يعمل بدون إنترنت أو ملفات خارجية)
// ============================================================================
Uint8List generateClickWavBytes() {
  const int sampleRate = 22050;
  const double durationSec = 0.04;
  final int numSamples = (sampleRate * durationSec).toInt();
  final int dataSize = numSamples * 2;
  final ByteData buffer = ByteData(44 + dataSize);

  void writeAscii(int offset, String text) {
    for (int i = 0; i < text.length; i++) {
      buffer.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  buffer.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  buffer.setUint32(16, 16, Endian.little);
  buffer.setUint16(20, 1, Endian.little); // PCM
  buffer.setUint16(22, 1, Endian.little); // Mono
  buffer.setUint32(24, sampleRate, Endian.little);
  buffer.setUint32(28, sampleRate * 2, Endian.little);
  buffer.setUint16(32, 2, Endian.little);
  buffer.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  buffer.setUint32(40, dataSize, Endian.little);

  for (int i = 0; i < numSamples; i++) {
    final double t = i / sampleRate;
    final double envelope = math.exp(-t * 135.0);
    final double wave =
        (0.65 * math.sin(2 * math.pi * 880 * t) +
            0.35 * math.sin(2 * math.pi * 1760 * t)) *
        envelope;
    final int sample = (wave * 24000).round().clamp(-32768, 32767);
    buffer.setInt16(44 + (i * 2), sample, Endian.little);
  }

  return buffer.buffer.asUint8List();
}

// ============================================================================
// الهيكل الرئيسي للتطبيق (MainShell)
// ============================================================================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<String> _defaultAdhkar = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'أستغفر الله',
    'لا إله إلا الله',
    'الصلاة على النبي',
  ];

  int _selectedNavIndex = 0;
  bool _isLoaded = false;

  // Tasbih state
  List<String> _tasbihPhrases = List<String>.from(_defaultAdhkar);
  int _selectedPhraseIndex = 0;
  int _currentCount = 0;
  int _currentCycle = 1;
  int _todayCount = 0;
  int _totalCount = 0;
  int _completedCycles = 0;
  int _dailyGoal = 1000;
  int _selectedMaterialIndex = 0;
  String _lastActiveDate = '';

  // Settings state (مفعلة افتراضياً)
  bool _vibrationEnabled = true;
  bool _soundEnabled = true;
  int _cycleTarget = 33;

  // Audio player
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final Uint8List _clickWavBytes;

  // Adhkar state
  late Map<String, List<DhikrItem>> _adhkarCategories;

  @override
  void initState() {
    super.initState();
    _clickWavBytes = generateClickWavBytes();
    _audioPlayer.setPlayerMode(PlayerMode.lowLatency);
    _initAdhkarData();
    _loadPreferences();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _initAdhkarData() {
    _adhkarCategories = {
      'أذكار الصباح': [
        DhikrItem(
          id: 'm1',
          text:
              'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
          virtue: 'من قالها حين يصبح أُعطي خير هذا اليوم وصُرف عنه شره.',
          targetCount: 1,
        ),
        DhikrItem(
          id: 'm2',
          text:
              'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
          virtue: 'سيد الاستغفار: من قالها موقناً بها فمات من يومه دخل الجنة.',
          targetCount: 1,
        ),
        DhikrItem(
          id: 'm3',
          text:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
          virtue: 'تحفظ قائلها من كل أذى وبلاء حتى يمسي.',
          targetCount: 3,
        ),
        DhikrItem(
          id: 'm4',
          text:
              'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَلِيمِ.',
          virtue: 'من قالها سبع مرات كفاه الله ما أهمه من أمر الدنيا والآخرة.',
          targetCount: 7,
        ),
        DhikrItem(
          id: 'm5',
          text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
          virtue: 'من قالها مائة مرة حُطت خطاياه وإن كانت مثل زبد البحر.',
          targetCount: 100,
        ),
      ],
      'أذكار المساء': [
        DhikrItem(
          id: 'e1',
          text:
              'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
          virtue: 'بداية مباركة للمساء وطلب الخير والحفظ في الليل.',
          targetCount: 1,
        ),
        DhikrItem(
          id: 'e2',
          text:
              'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
          virtue: 'من قالها ثلاث مرات لم يضره شيء في تلك الليلة.',
          targetCount: 3,
        ),
        DhikrItem(
          id: 'e3',
          text:
              'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
          virtue: 'كان حقاً على الله أن يرضيه يوم القيامة.',
          targetCount: 3,
        ),
        DhikrItem(
          id: 'e4',
          text:
              'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
          virtue: 'تجديد التوكل واليقين بالله عند دخول المساء.',
          targetCount: 1,
        ),
        DhikrItem(
          id: 'e5',
          text: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ.',
          virtue: 'تطهر القلب وتجلب الرزق والبركة وتكفر السيئات.',
          targetCount: 33,
        ),
      ],
      'أذكار بعد الصلاة': [
        DhikrItem(
          id: 'p1',
          text:
              'أَسْتَغْفِرُ اللَّهَ (ثلاثاً) اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
          virtue: 'سنة ثابتة عن النبي ﷺ فور التسليم من الصلاة المكتوبة.',
          targetCount: 1,
        ),
        DhikrItem(
          id: 'p2',
          text: 'سُبْحَانَ اللَّهِ.',
          virtue: 'تسبيح الله دبر كل صلاة يغفر الخطايا وإن كانت مثل زبد البحر.',
          targetCount: 33,
        ),
        DhikrItem(
          id: 'p3',
          text: 'الْحَمْدُ لِلَّهِ.',
          virtue: 'تملأ الميزان وتزيد في النعم والبركة.',
          targetCount: 33,
        ),
        DhikrItem(
          id: 'p4',
          text: 'اللَّهُ أَكْبَرُ.',
          virtue: 'تمام المئة بالتكبير تعظيماً لله بعد الفريضة.',
          targetCount: 33,
        ),
        DhikrItem(
          id: 'p5',
          text:
              'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
          virtue: 'تُختم بها المائة بعد التسبيح والتحميد والتكبير.',
          targetCount: 1,
        ),
      ],
      'أدعية قرآنية': [
        DhikrItem(
          id: 'q1',
          text:
              'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ.',
          virtue:
              'من أكثر الأدعية التي كان يدعو بها النبي ﷺ لشمولها خيري الدنيا والآخرة.',
          targetCount: 3,
        ),
        DhikrItem(
          id: 'q2',
          text: 'رَبِّ اشْرَحْ لِي صَدْرِي * وَيَسِّرْ لِي أَمْرِي.',
          virtue: 'دعاء نبي الله موسى عليه السلام لطلب الطمأنينة وتيسير الأمور.',
          targetCount: 3,
        ),
        DhikrItem(
          id: 'q3',
          text:
              'لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ.',
          virtue:
              'دعوة ذي النون؛ ما دعا بها مسلم في شيء قط إلا استجاب الله له.',
          targetCount: 7,
        ),
        DhikrItem(
          id: 'q4',
          text:
              'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ.',
          virtue: 'دعاء الثبات على الهداية وطلب الرحمة الواسعة.',
          targetCount: 3,
        ),
        DhikrItem(
          id: 'q5',
          text: 'رَبِّ زِدْنِي عِلْمًا.',
          virtue: 'دعاء قرآني مبارك لطلب العلم النافع والفهم.',
          targetCount: 3,
        ),
      ],
    };
  }

  String _todayString() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();
    final savedDate = prefs.getString('last_active_date') ?? today;

    final savedPhrases = prefs.getStringList('tasbih_phrases');
    final savedAdhkarRaw = prefs.getString('adhkar_progress');

    if (savedAdhkarRaw != null) {
      try {
        final Map<String, dynamic> decoded =
            jsonDecode(savedAdhkarRaw) as Map<String, dynamic>;
        for (final list in _adhkarCategories.values) {
          for (final item in list) {
            if (decoded.containsKey(item.id)) {
              item.remainingCount = (decoded[item.id] as num).toInt();
            }
          }
        }
      } catch (_) {}
    }

    setState(() {
      if (savedPhrases != null && savedPhrases.isNotEmpty) {
        _tasbihPhrases = savedPhrases;
      }
      _selectedPhraseIndex = (prefs.getInt('selected_phrase_index') ?? 0)
          .clamp(0, _tasbihPhrases.length - 1);
      _currentCount = prefs.getInt('current_count') ?? 0;
      _currentCycle = prefs.getInt('current_cycle') ?? 1;
      _todayCount =
          savedDate == today ? (prefs.getInt('today_count') ?? 0) : 0;
      _totalCount = prefs.getInt('total_count') ?? 0;
      _completedCycles = prefs.getInt('completed_cycles') ?? 0;
      _dailyGoal = prefs.getInt('daily_goal') ?? 1000;
      _selectedMaterialIndex = (prefs.getInt('selected_material_index') ?? 0)
          .clamp(0, kTasbihMaterials.length - 1);
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _cycleTarget = prefs.getInt('cycle_target') ?? 33;
      _lastActiveDate = today;
      _isLoaded = true;
    });

    if (savedDate != today) {
      await _savePreferences();
    }
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('tasbih_phrases', _tasbihPhrases);
    await prefs.setInt('selected_phrase_index', _selectedPhraseIndex);
    await prefs.setInt('current_count', _currentCount);
    await prefs.setInt('current_cycle', _currentCycle);
    await prefs.setInt('today_count', _todayCount);
    await prefs.setInt('total_count', _totalCount);
    await prefs.setInt('completed_cycles', _completedCycles);
    await prefs.setInt('daily_goal', _dailyGoal);
    await prefs.setInt('selected_material_index', _selectedMaterialIndex);
    await prefs.setBool('vibration_enabled', _vibrationEnabled);
    await prefs.setBool('sound_enabled', _soundEnabled);
    await prefs.setInt('cycle_target', _cycleTarget);
    await prefs.setString('last_active_date', _lastActiveDate);

    final Map<String, int> adhkarMap = {};
    for (final list in _adhkarCategories.values) {
      for (final item in list) {
        adhkarMap[item.id] = item.remainingCount;
      }
    }
    await prefs.setString('adhkar_progress', jsonEncode(adhkarMap));
  }

  Future<void> _playFeedback({bool cycleCompleted = false}) async {
    if (_vibrationEnabled) {
      try {
        final hasVibrator = await Vibration.hasVibrator();
        if (hasVibrator) {
          await Vibration.vibrate(duration: cycleCompleted ? 90 : 40);
        } else {
          HapticFeedback.lightImpact();
        }
      } catch (_) {
        HapticFeedback.lightImpact();
      }
    }
    if (_soundEnabled) {
      try {
        await _audioPlayer.stop();
        await _audioPlayer.play(BytesSource(_clickWavBytes), volume: 0.9);
      } catch (_) {
        SystemSound.play(SystemSoundType.click);
      }
    }
  }

  void _incrementTasbih() {
    final today = _todayString();
    if (_lastActiveDate != today) {
      _lastActiveDate = today;
      _todayCount = 0;
    }

    bool cycleFinished = false;
    setState(() {
      _currentCount += 1;
      _todayCount += 1;
      _totalCount += 1;

      if (_currentCount >= _cycleTarget) {
        _currentCount = 0;
        _currentCycle += 1;
        _completedCycles += 1;
        cycleFinished = true;
      }
    });

    _playFeedback(cycleCompleted: cycleFinished);
    _savePreferences();
  }

  void _selectPhrase(int index) {
    setState(() {
      _selectedPhraseIndex = index;
    });
    _savePreferences();
  }

  void _addCustomPhrase(String phrase) {
    final trimmed = phrase.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _tasbihPhrases.add(trimmed);
      _selectedPhraseIndex = _tasbihPhrases.length - 1;
    });
    _savePreferences();
  }

  void _resetCurrentCounter() {
    setState(() {
      _currentCount = 0;
      _currentCycle = 1;
    });
    _savePreferences();
  }

  void _selectMaterial(int index) {
    if (_vibrationEnabled) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _selectedMaterialIndex = index;
    });
    _savePreferences();
  }

  void _updateDailyGoal(int newGoal) {
    if (newGoal < 1) return;
    setState(() {
      _dailyGoal = newGoal;
    });
    _savePreferences();
  }

  void _decrementAdhkarItem(DhikrItem item) {
    if (item.remainingCount <= 0) return;
    setState(() {
      item.remainingCount -= 1;
    });
    _playFeedback(cycleCompleted: item.remainingCount == 0);
    _savePreferences();
  }

  void _resetAdhkarCategory(String category) {
    final list = _adhkarCategories[category];
    if (list == null) return;
    setState(() {
      for (final item in list) {
        item.remainingCount = item.targetCount;
      }
    });
    _savePreferences();
  }

  void _toggleVibration(bool value) {
    setState(() {
      _vibrationEnabled = value;
    });
    _savePreferences();
  }

  void _toggleSound(bool value) {
    setState(() {
      _soundEnabled = value;
    });
    _savePreferences();
  }

  void _setCycleTarget(int target) {
    setState(() {
      _cycleTarget = target;
      if (_currentCount >= _cycleTarget) {
        _currentCount = _currentCount % _cycleTarget;
      }
    });
    _savePreferences();
  }

  void _resetAllStatistics() {
    setState(() {
      _currentCount = 0;
      _currentCycle = 1;
      _todayCount = 0;
      _totalCount = 0;
      _completedCycles = 0;
    });
    _savePreferences();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.gold),
        ),
      );
    }

    final material = kTasbihMaterials[_selectedMaterialIndex];

    return Scaffold(
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          TasbihPage(
            phrases: _tasbihPhrases,
            selectedPhraseIndex: _selectedPhraseIndex,
            currentCount: _currentCount,
            currentCycle: _currentCycle,
            cycleTarget: _cycleTarget,
            todayCount: _todayCount,
            totalCount: _totalCount,
            dailyGoal: _dailyGoal,
            material: material,
            selectedMaterialIndex: _selectedMaterialIndex,
            onTapBead: _incrementTasbih,
            onSelectPhrase: _selectPhrase,
            onAddPhrase: _addCustomPhrase,
            onResetCounter: _resetCurrentCounter,
            onSelectMaterial: _selectMaterial,
            onUpdateDailyGoal: _updateDailyGoal,
          ),
          AdhkarPage(
            categories: _adhkarCategories,
            onTapItem: _decrementAdhkarItem,
            onResetCategory: _resetAdhkarCategory,
          ),
          StatsPage(
            todayCount: _todayCount,
            totalCount: _totalCount,
            completedCycles: _completedCycles,
            dailyGoal: _dailyGoal,
          ),
          SettingsPage(
            vibrationEnabled: _vibrationEnabled,
            soundEnabled: _soundEnabled,
            cycleTarget: _cycleTarget,
            onToggleVibration: _toggleVibration,
            onToggleSound: _toggleSound,
            onChangeCycleTarget: _setCycleTarget,
            onResetAllStats: _resetAllStatistics,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.gold.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedNavIndex,
          onTap: (index) {
            setState(() {
              _selectedNavIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.blur_circular_rounded),
              label: 'المسبحة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_rounded),
              label: 'الأذكار',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'الإحصائيات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// رسام الزخارف الهندسية الإسلامية للخلفية
// ============================================================================
class IslamicPatternPainter extends CustomPainter {
  final Color color;

  IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const double cellSize = 72.0;
    final int cols = (size.width / cellSize).ceil() + 1;
    final int rows = (size.height / cellSize).ceil() + 1;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cx = c * cellSize;
        final cy = r * cellSize;
        final center = Offset(cx, cy);
        const radius = cellSize * 0.34;

        // 8-pointed Islamic star (Khatam)
        _drawRotatedSquare(canvas, center, radius, 0, paint);
        _drawRotatedSquare(canvas, center, radius, math.pi / 4, paint);
        canvas.drawCircle(center, radius * 0.42, paint);
      }
    }
  }

  void _drawRotatedSquare(
      Canvas canvas, Offset center, double radius, double angle, Paint paint) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final a = angle + (i * math.pi / 2);
      final pt = Offset(
        center.dx + radius * math.cos(a),
        center.dy + radius * math.sin(a),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

// ============================================================================
// الصفحة الأولى: المسبحة (مع الخلفية الإسلامية + حركة الخرز + الميكروفون)
// ============================================================================
class TasbihPage extends StatefulWidget {
  final List<String> phrases;
  final int selectedPhraseIndex;
  final int currentCount;
  final int currentCycle;
  final int cycleTarget;
  final int todayCount;
  final int totalCount;
  final int dailyGoal;
  final TasbihMaterial material;
  final int selectedMaterialIndex;
  final VoidCallback onTapBead;
  final ValueChanged<int> onSelectPhrase;
  final ValueChanged<String> onAddPhrase;
  final VoidCallback onResetCounter;
  final ValueChanged<int> onSelectMaterial;
  final ValueChanged<int> onUpdateDailyGoal;

  const TasbihPage({
    super.key,
    required this.phrases,
    required this.selectedPhraseIndex,
    required this.currentCount,
    required this.currentCycle,
    required this.cycleTarget,
    required this.todayCount,
    required this.totalCount,
    required this.dailyGoal,
    required this.material,
    required this.selectedMaterialIndex,
    required this.onTapBead,
    required this.onSelectPhrase,
    required this.onAddPhrase,
    required this.onResetCounter,
    required this.onSelectMaterial,
    required this.onUpdateDailyGoal,
  });

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  double _baseAngle = 0.0;
  double _targetAngle = 0.0;
  double _dragAccumulated = 0.0;

  // Speech-to-Text state
  final SpeechToText _speech = SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;
  String _lastHeardText = '';
  int _sessionMatchedCount = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _speech.stop();
    super.dispose();
  }

  void _triggerTasbih() {
    const double step = (2 * math.pi) / 33;
    _baseAngle = _currentAngle();
    _targetAngle = _baseAngle + step;
    _animController.forward(from: 0.0);
    widget.onTapBead();
  }

  double _currentAngle() {
    final t = Curves.easeOutCubic.transform(_animController.value);
    return _baseAngle + (_targetAngle - _baseAngle) * t;
  }

  String _normalizeArabic(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  List<String> _recognizedKeywords() {
    final selected = _normalizeArabic(
        widget.phrases[widget.selectedPhraseIndex]);
    return <String>{
      selected,
      'سبحان الله',
      'الحمد لله',
      'الله اكبر',
      'استغفر الله',
      'لا اله الا الله',
      'اللهم صل',
      'صلي الله',
    }.where((e) => e.isNotEmpty).toList();
  }

  int _countPhraseMatches(String normalizedTranscript) {
    int totalMatches = 0;
    for (final keyword in _recognizedKeywords()) {
      final matches = RegExp(RegExp.escape(keyword))
          .allMatches(normalizedTranscript)
          .length;
      if (matches > 0) {
        totalMatches += matches;
      }
    }
    return totalMatches;
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() {
        _isListening = false;
      });
      return;
    }

    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _isListening = false;
          });
        },
      );
    }

    if (!_speechAvailable) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'تعذر تشغيل الميكروفون. تأكد من منح إذن التسجيل الصوتي للتطبيق.'),
          backgroundColor: AppColors.surfaceCard,
        ),
      );
      return;
    }

    String? arabicLocaleId;
    try {
      final locales = await _speech.locales();
      for (final loc in locales) {
        if (loc.localeId.toLowerCase().startsWith('ar')) {
          arabicLocaleId = loc.localeId;
          break;
        }
      }
    } catch (_) {}

    _sessionMatchedCount = 0;
    setState(() {
      _isListening = true;
      _lastHeardText = 'استمع الآن... انطق الذكر';
    });

    await _speech.listen(
      onResult: _onSpeechResult,
      localeId: arabicLocaleId ?? 'ar-SA',
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
      ),
    );
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    final words = result.recognizedWords.trim();
    if (words.isEmpty) return;

    final normalized = _normalizeArabic(words);
    final matchesNow = _countPhraseMatches(normalized);

    if (matchesNow > _sessionMatchedCount) {
      final delta = matchesNow - _sessionMatchedCount;
      _sessionMatchedCount = matchesNow;
      for (int i = 0; i < delta; i++) {
        _triggerTasbih();
      }
    }

    setState(() {
      _lastHeardText = words;
    });

    if (result.finalResult) {
      _sessionMatchedCount = 0;
    }
  }

  Future<void> _showAddPhraseDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
        ),
        title: const Text(
          'إضافة ذكر مخصص',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'اكتب الذكر هنا...',
            hintStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.bgDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: AppColors.gold.withValues(alpha: 0.4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gold),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'إلاء',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.bgDark,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      widget.onAddPhrase(result);
    }
  }

  Future<void> _showGoalDialog() async {
    final controller = TextEditingController(text: widget.dailyGoal.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
        ),
        title: const Text(
          'تعديل الهدف اليومي',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: 'عدد التسبيحات المستهدف يومياً',
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.bgDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gold),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.bgDark,
            ),
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val > 0) {
                Navigator.pop(ctx, val);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (result != null) {
      widget.onUpdateDailyGoal(result);
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
        ),
        title: const Text(
          'تصفير العداد الحالي',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'هل تريد إعادة العداد الحالي ورقم الدورة إلى الصفر؟ لن تتأثر الإحصائيات التراكمية.',
          style: TextStyle(color: AppColors.textPrimary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC94A4A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onResetCounter();
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalProgress =
        (widget.todayCount / widget.dailyGoal).clamp(0.0, 1.0);
    final selectedPhrase = widget.phrases[widget.selectedPhraseIndex];

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. تدرج لوني متغير حسب خامة المسبحة
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                widget.material.bgTop,
                widget.material.bgBottom,
              ],
            ),
          ),
        ),
        // 2. زخارف هندسية إسلامية فنية
        CustomPaint(
          painter: IslamicPatternPainter(
            color: AppColors.gold.withValues(alpha: 0.075),
          ),
        ),
        // 3. طبقة تعتيم داكنة لضمان وضوح الأرقام والخرزات
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.95,
              colors: [
                Colors.black.withValues(alpha: 0.18),
                Colors.black.withValues(alpha: 0.62),
              ],
            ),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final ringSize = math
                  .min(constraints.maxWidth * 0.72, constraints.maxHeight * 0.42)
                  .clamp(190.0, 305.0);

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Header + Mic Button + Goal + Phrases
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceCard
                                        .withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color:
                                          AppColors.gold.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome,
                                          color: AppColors.gold, size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'مسبحة النور',
                                        style: TextStyle(
                                          color: AppColors.goldLight,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // زر الميكروفون للتسبيح الصوتي
                                    InkWell(
                                      onTap: _toggleListening,
                                      borderRadius: BorderRadius.circular(20),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 220),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _isListening
                                              ? AppColors.gold
                                              : AppColors.surfaceCard
                                                  .withValues(alpha: 0.88),
                                          border: Border.all(
                                            color: _isListening
                                                ? AppColors.goldLight
                                                : AppColors.gold
                                                    .withValues(alpha: 0.4),
                                          ),
                                          boxShadow: _isListening
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.gold
                                                        .withValues(alpha: 0.45),
                                                    blurRadius: 12,
                                                  )
                                                ]
                                              : null,
                                        ),
                                        child: Icon(
                                          _isListening
                                              ? Icons.mic_rounded
                                              : Icons.mic_none_rounded,
                                          color: _isListening
                                              ? AppColors.bgDark
                                              : AppColors.gold,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: _showGoalDialog,
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 11, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceCard
                                              .withValues(alpha: 0.88),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.gold
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.flag_rounded,
                                                color: AppColors.gold,
                                                size: 15),
                                            const SizedBox(width: 5),
                                            Text(
                                              '${widget.todayCount} / ${widget.dailyGoal}',
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.edit,
                                                color: AppColors.gold,
                                                size: 13),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (_isListening) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.gold.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.graphic_eq_rounded,
                                        color: AppColors.goldLight, size: 16),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        _lastHeardText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.goldLight,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: goalProgress,
                                minHeight: 6,
                                backgroundColor: AppColors.surfaceCard
                                    .withValues(alpha: 0.9),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.gold),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 42,
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: _showAddPhraseDialog,
                                    borderRadius: BorderRadius.circular(21),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.gold
                                            .withValues(alpha: 0.15),
                                        border: Border.all(
                                          color: AppColors.gold,
                                          width: 1.3,
                                        ),
                                      ),
                                      child: const Icon(Icons.add,
                                          color: AppColors.gold, size: 22),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: widget.phrases.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(width: 8),
                                      itemBuilder: (context, index) {
                                        final isSelected = index ==
                                            widget.selectedPhraseIndex;
                                        return GestureDetector(
                                          onTap: () =>
                                              widget.onSelectPhrase(index),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 8),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? AppColors.gold
                                                  : AppColors.surfaceCard
                                                      .withValues(alpha: 0.88),
                                              borderRadius:
                                                  BorderRadius.circular(22),
                                              border: Border.all(
                                                color: isSelected
                                                    ? AppColors.goldLight
                                                    : AppColors.gold
                                                        .withValues(alpha: 0.25),
                                              ),
                                            ),
                                            child: Text(
                                              widget.phrases[index],
                                              style: TextStyle(
                                                color: isSelected
                                                    ? AppColors.bgDark
                                                    : AppColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Center Dhikr & Rotating Beads
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            children: [
                              Text(
                                selectedPhrase,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.goldLight,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _triggerTasbih,
                                onVerticalDragUpdate: (details) {
                                  _dragAccumulated += details.delta.dy;
                                  if (_dragAccumulated.abs() > 24) {
                                    _dragAccumulated = 0;
                                    _triggerTasbih();
                                  }
                                },
                                onVerticalDragEnd: (_) =>
                                    _dragAccumulated = 0,
                                child: SizedBox(
                                  width: ringSize,
                                  height: ringSize,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      AnimatedBuilder(
                                        animation: _animController,
                                        builder: (context, _) {
                                          return CustomPaint(
                                            size: Size(ringSize, ringSize),
                                            painter: TasbihBeadsPainter(
                                              rotationAngle: _currentAngle(),
                                              material: widget.material,
                                              pulseProgress:
                                                  1.0 - _animController.value,
                                            ),
                                          );
                                        },
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${widget.currentCount}',
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: ringSize * 0.22,
                                              fontWeight: FontWeight.bold,
                                              height: 1.0,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppColors.gold
                                                  .withValues(alpha: 0.18),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: AppColors.gold
                                                    .withValues(alpha: 0.4),
                                              ),
                                            ),
                                            child: Text(
                                              'الدورة ${widget.currentCycle}  •  من ${widget.cycleTarget}',
                                              style: const TextStyle(
                                                color: AppColors.goldLight,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'الإجمالي التراكمي: ${widget.totalCount}',
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCard
                                      .withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Text(
                                  'انقر أو اسحب الخرز للأسفل للتسبيح',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom Material Selector & Reset Button
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                AppColors.surfaceCard.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 38,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: kTasbihMaterials.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final mat = kTasbihMaterials[index];
                                    final isSelected = index ==
                                        widget.selectedMaterialIndex;
                                    return GestureDetector(
                                      onTap: () =>
                                          widget.onSelectMaterial(index),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.gold
                                                  .withValues(alpha: 0.18)
                                              : AppColors.bgDark
                                                  .withValues(alpha: 0.7),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.gold
                                                : Colors.white
                                                    .withValues(alpha: 0.12),
                                            width: isSelected ? 1.5 : 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 14,
                                              height: 14,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: RadialGradient(
                                                  colors: [
                                                    mat.beadHighlight,
                                                    mat.beadBase,
                                                    mat.beadShadow,
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              mat.name,
                                              style: TextStyle(
                                                color: isSelected
                                                    ? AppColors.goldLight
                                                    : AppColors.textPrimary,
                                                fontSize: 12,
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 130,
                                height: 36,
                                child: OutlinedButton.icon(
                                  onPressed: _confirmReset,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFFF7A7A),
                                    side: const BorderSide(
                                        color: Color(0x88C94A4A)),
                                    backgroundColor: const Color(0x22C94A4A),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 16),
                                  label: const Text(
                                    'تصفير',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class TasbihBeadsPainter extends CustomPainter {
  final double rotationAngle;
  final TasbihMaterial material;
  final double pulseProgress;

  TasbihBeadsPainter({
    required this.rotationAngle,
    required this.material,
    required this.pulseProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringRadius = (size.width / 2) - 22;
    const int beadCount = 33;
    final double baseBeadRadius = (ringRadius * 0.082).clamp(6.5, 11.5);

    // Connecting golden thread
    final threadPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, ringRadius, threadPaint);

    // Draw all 33 beads moving forward along the string
    for (int i = 0; i < beadCount; i++) {
      final angle =
          rotationAngle + (i * 2 * math.pi / beadCount) - (math.pi / 2);
      final bx = center.dx + ringRadius * math.cos(angle);
      final by = center.dy + ringRadius * math.sin(angle);
      final beadCenter = Offset(bx, by);

      // Subtle alternating bead sizing & pulse at the top (12 o'clock)
      final normalizedSin = math.sin(angle);
      final isTopBead = normalizedSin < -0.94;
      final beadRadius = isTopBead
          ? baseBeadRadius * (1.14 + 0.08 * pulseProgress)
          : baseBeadRadius;

      // Drop shadow
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(
          beadCenter + const Offset(2, 4), beadRadius, shadowPaint);

      // 3D spherical bead gradient
      final rect = Rect.fromCircle(center: beadCenter, radius: beadRadius);
      final beadPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 0.85,
          colors: [
            material.beadHighlight,
            material.beadBase,
            material.beadShadow,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect);

      canvas.drawCircle(beadCenter, beadRadius, beadPaint);

      // Rotating wood grain or divider bead accent
      if (material.hasWoodGrain) {
        final grainPaint = Paint()
          ..color = material.beadShadow.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawArc(
          Rect.fromCircle(center: beadCenter, radius: beadRadius * 0.62),
          angle + 0.2,
          2.2,
          false,
          grainPaint,
        );
      }

      // Golden spacer beads every 11 beads (and Imamah marker on bead 0)
      if (i % 11 == 0) {
        final markerPaint = Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 0 ? 2.2 : 1.3;
        canvas.drawCircle(beadCenter, beadRadius + 1.8, markerPaint);
      }
    }

    // Fixed ornate Imamah tassel at the bottom (6 o'clock)
    final tasselTop =
        Offset(center.dx, center.dy + ringRadius + baseBeadRadius);
    final tasselPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
      ).createShader(
        Rect.fromLTWH(tasselTop.dx - 6, tasselTop.dy, 12, 22),
      );

    final path = Path()
      ..moveTo(tasselTop.dx - 3, tasselTop.dy)
      ..lineTo(tasselTop.dx + 3, tasselTop.dy)
      ..lineTo(tasselTop.dx + 6, tasselTop.dy + 18)
      ..lineTo(tasselTop.dx, tasselTop.dy + 22)
      ..lineTo(tasselTop.dx - 6, tasselTop.dy + 18)
      ..close();
    canvas.drawPath(path, tasselPaint);
  }

  @override
  bool shouldRepaint(covariant TasbihBeadsPainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle ||
        oldDelegate.material.id != material.id ||
        oldDelegate.pulseProgress != pulseProgress;
  }
}

// ============================================================================
// الصفحة الثانية: الأذكار اليومية
// ============================================================================
class AdhkarPage extends StatelessWidget {
  final Map<String, List<DhikrItem>> categories;
  final ValueChanged<DhikrItem> onTapItem;
  final ValueChanged<String> onResetCategory;

  const AdhkarPage({
    super.key,
    required this.categories,
    required this.onTapItem,
    required this.onResetCategory,
  });

  @override
  Widget build(BuildContext context) {
    final categoryKeys = categories.keys.toList();

    return DefaultTabController(
      length: categoryKeys.length,
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu_book_rounded,
                        color: AppColors.gold, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'الأذكار اليومية',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicator: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.bgDark,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  tabs: categoryKeys.map((title) => Tab(text: title)).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: categoryKeys.map((category) {
                    final items = categories[category]!;
                    final completedCount =
                        items.where((e) => e.remainingCount == 0).length;

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'المكتمل: $completedCount من ${items.length}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => onResetCategory(category),
                                icon: const Icon(Icons.refresh_rounded,
                                    size: 16, color: AppColors.gold),
                                label: const Text(
                                  'إعادة ضبط الصفحة',
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, idx) {
                              final item = items[idx];
                              final isDone = item.remainingCount == 0;
                              return InkWell(
                                onTap: isDone ? null : () => onTapItem(item),
                                borderRadius: BorderRadius.circular(16),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isDone
                                        ? AppColors.successGreen
                                            .withValues(alpha: 0.16)
                                        : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isDone
                                          ? AppColors.successGreen
                                          : AppColors.gold
                                              .withValues(alpha: 0.28),
                                      width: isDone ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        item.text,
                                        style: TextStyle(
                                          color: isDone
                                              ? AppColors.textPrimary
                                                  .withValues(alpha: 0.78)
                                              : AppColors.textPrimary,
                                          fontSize: 16,
                                          height: 1.7,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.bgDark
                                              .withValues(alpha: 0.5),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          'الفضل: ${item.virtue}',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12.5,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            isDone
                                                ? 'تم إتمام الذكر'
                                                : 'اضغط على البطاقة للعد',
                                            style: TextStyle(
                                              color: isDone
                                                  ? AppColors.successGreen
                                                  : AppColors.textSecondary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 14, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: isDone
                                                  ? AppColors.successGreen
                                                  : AppColors.gold,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: isDone
                                                ? const Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.check_rounded,
                                                          color: Colors.white,
                                                          size: 16),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        'تم',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : Text(
                                                    'المتبقي: ${item.remainingCount}',
                                                    style: const TextStyle(
                                                      color: AppColors.bgDark,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// الصفحة الثالثة: الإحصائيات والإنجازات
// ============================================================================
class StatsPage extends StatelessWidget {
  final int todayCount;
  final int totalCount;
  final int completedCycles;
  final int dailyGoal;

  const StatsPage({
    super.key,
    required this.todayCount,
    required this.totalCount,
    required this.completedCycles,
    required this.dailyGoal,
  });

  @override
  Widget build(BuildContext context) {
    final badges = [
      (
        title: 'وسام 100 تسبيحة',
        subtitle: 'بداية مباركة في ذكر الله',
        target: 100,
        icon: Icons.looks_one_rounded,
      ),
      (
        title: 'وسام 500 تسبيحة',
        subtitle: 'مواظبة طيبة وقلب مطمئن',
        target: 500,
        icon: Icons.star_half_rounded,
      ),
      (
        title: 'وسام 1000 تسبيحة',
        subtitle: 'همة عالية في الذكر والتسبيح',
        target: 1000,
        icon: Icons.workspace_premium_rounded,
      ),
      (
        title: 'وسام 5000 تسبيحة',
        subtitle: 'من الذاكرين الله كثيراً بإذن الله',
        target: 5000,
        icon: Icons.emoji_events_rounded,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart_rounded,
                      color: AppColors.gold, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'الإحصائيات والإنجازات',
                    style: TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _StatCard(
                title: 'تسبيحات اليوم',
                value: '$todayCount',
                subtitle: 'الهدف اليومي: $dailyGoal تسبيحة',
                icon: Icons.today_rounded,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'الإجمالي الكلي',
                      value: '$totalCount',
                      subtitle: 'منذ التثبيت',
                      icon: Icons.all_inclusive_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'الدورات المكتملة',
                      value: '$completedCycles',
                      subtitle: 'دورة تسبيح',
                      icon: Icons.loop_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Row(
                children: [
                  Icon(Icons.military_tech_rounded,
                      color: AppColors.gold, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'الأوسمة والإنجازات',
                    style: TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.96,
                ),
                itemBuilder: (context, index) {
                  final badge = badges[index];
                  final unlocked = totalCount >= badge.target;
                  final progress = (totalCount / badge.target).clamp(0.0, 1.0);

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: unlocked
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.gold.withValues(alpha: 0.25),
                                AppColors.surfaceCard,
                              ],
                            )
                          : null,
                      color: unlocked ? null : AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: unlocked
                            ? AppColors.gold
                            : Colors.white.withValues(alpha: 0.1),
                        width: unlocked ? 1.8 : 1,
                      ),
                      boxShadow: unlocked
                          ? [
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.22),
                                blurRadius: 14,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: unlocked
                                ? AppColors.gold.withValues(alpha: 0.22)
                                : Colors.white.withValues(alpha: 0.06),
                            border: Border.all(
                              color: unlocked
                                  ? AppColors.gold
                                  : Colors.grey.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Icon(
                            badge.icon,
                            size: 28,
                            color: unlocked ? AppColors.goldLight : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          badge.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: unlocked
                                ? AppColors.goldLight
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          badge.subtitle,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!unlocked)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: AppColors.bgDark,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.grey),
                            ),
                          )
                        else
                          const Text(
                            'مكتمل ✓',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.goldLight,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// الصفحة الرابعة: الإعدادات والمعلومات
// ============================================================================
class SettingsPage extends StatelessWidget {
  final bool vibrationEnabled;
  final bool soundEnabled;
  final int cycleTarget;
  final ValueChanged<bool> onToggleVibration;
  final ValueChanged<bool> onToggleSound;
  final ValueChanged<int> onChangeCycleTarget;
  final VoidCallback onResetAllStats;

  const SettingsPage({
    super.key,
    required this.vibrationEnabled,
    required this.soundEnabled,
    required this.cycleTarget,
    required this.onToggleVibration,
    required this.onToggleSound,
    required this.onChangeCycleTarget,
    required this.onResetAllStats,
  });

  Future<void> _confirmResetAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x88C94A4A)),
        ),
        title: const Text(
          'تحذير: تصفير جميع الإحصائيات',
          style:
              TextStyle(color: Color(0xFFFF7A7A), fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في مسح جميع الإحصائيات (تسبيحات اليوم، الإجمالي الكلي، الدورات المكتملة، والأوسمة)؟ لا يمكن التراجع عن هذه الخطوة.',
          style: TextStyle(color: AppColors.textPrimary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC94A4A),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('نعم، تصفير الكل'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onResetAllStats();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تصفير جميع الإحصائيات بنجاح'),
            backgroundColor: AppColors.surfaceCard,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCycle100 = cycleTarget == 100;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.settings_rounded, color: AppColors.gold, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'الإعدادات والمعلومات',
                    style: TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(18),
                  border:
                      Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: vibrationEnabled,
                      onChanged: onToggleVibration,
                      secondary: const Icon(Icons.vibration_rounded,
                          color: AppColors.gold),
                      title: const Text(
                        'الاهتزاز عند التسبيح',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'تفعيل الاهتزاز الواضح مع كل تسبيحة',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                    Divider(
                        height: 1,
                        color: AppColors.gold.withValues(alpha: 0.12)),
                    SwitchListTile(
                      value: soundEnabled,
                      onChanged: onToggleSound,
                      secondary: const Icon(Icons.volume_up_rounded,
                          color: AppColors.gold),
                      title: const Text(
                        'صوت النقرة',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'تشغيل صوت نقرة خفيف مدمج أثناء الذكر',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                    Divider(
                        height: 1,
                        color: AppColors.gold.withValues(alpha: 0.12)),
                    SwitchListTile(
                      value: isCycle100,
                      onChanged: (val) => onChangeCycleTarget(val ? 100 : 33),
                      secondary: const Icon(Icons.repeat_rounded,
                          color: AppColors.gold),
                      title: Text(
                        'نظام الدورة ($cycleTarget تسبيحة)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'التبديل بين دورة 33 تسبيحة ودورة 100 تسبيحة',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmResetAll(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF7A7A),
                    side: const BorderSide(color: Color(0x88C94A4A)),
                    backgroundColor: const Color(0x1AC94A4A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.delete_forever_rounded),
                  label: const Text(
                    'تصفير جميع الإحصائيات',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const _InfoSectionCard(
                icon: Icons.info_outline_rounded,
                title: 'حول التطبيق',
                body:
                    'تطبيق "مسبحة النور" هو رفيقك اليومي لذكر الله تعالى، مصمم بعناية بواجهة عربية هادئة وألوان داكنة مريحة للعين مع لمسات ذهبية، ويضم مسبحة تفاعلية بخامات متعددة، وأذكاراً يومية، والتسبيح الصوتي، وإحصائيات تحفيزية.',
              ),
              const SizedBox(height: 12),
              const _InfoSectionCard(
                icon: Icons.privacy_tip_outlined,
                title: 'سياسة الخصوصية',
                body:
                    'تطبيق مسبحة النور مجاني بالكامل، ويعمل بدون الحاجة إلى اتصال بالإنترنت. يحترم التطبيق خصوصيتك بشكل تام؛ حيث لا يجمع أو يرسل أو يشارك أي بيانات شخصية أو تسجيلات صوتية أو معلومات استخدام مع أي جهة خارجية، وتُحفظ جميع أعداد التسبيح والإعدادات محلياً على ذاكرة هاتفك فقط.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoSectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
