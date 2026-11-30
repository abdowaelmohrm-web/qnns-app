import 'dart:async';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

late final AudioPlayer bgmPlayer;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bgmPlayer = AudioPlayer();
  try {
    await bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await bgmPlayer.setVolume(0.4);
    await bgmPlayer.play(AssetSource('bgm.mp3'));
  } catch (_) {}

  runApp(const QnnaSShatApp());
}

abstract final class AppColors {
  static const Color matteBlack = Color(0xFF0A0A0A);
  static const Color surfaceDark = Color(0xFF141414);
  static const Color surfaceCard = Color(0xFF181818);
  static const Color receiverGrey = Color(0xFF232323);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldBright = Color(0xFFF0D77B);
  static const Color textPrimary = Color(0xFFF6F2E9);
  static const Color textMuted = Color(0xFF9C9689);
  static const Color divider = Color(0xFF282317);
  static const Color onlineGreen = Color(0xFF34D399);
}

class QnnaSShatApp extends StatelessWidget {
  const QnnaSShatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseDark = ThemeData.dark(useMaterial3: true);
    final cairoTextTheme = GoogleFonts.cairoTextTheme(baseDark.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return MaterialApp(
      title: 'QnnaS shat',
      debugShowCheckedModeBanner: false,
      theme: baseDark.copyWith(
        scaffoldBackgroundColor: AppColors.matteBlack,
        primaryColor: AppColors.gold,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.gold,
          onPrimary: AppColors.matteBlack,
          secondary: AppColors.goldBright,
          onSecondary: AppColors.matteBlack,
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textPrimary,
        ),
        textTheme: cairoTextTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.matteBlack,
          foregroundColor: AppColors.gold,
          elevation: 0,
          centerTitle: false,
          iconTheme: const IconThemeData(color: AppColors.gold),
          titleTextStyle: GoogleFonts.cairo(
            color: AppColors.gold,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        dividerColor: AppColors.divider,
      ),
      home: const SplashScreen(),
    );
  }
}

Route<T> _cinematicRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 650),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

// ============================================================================
// 1. SPLASH SCREEN
// ============================================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  final AudioPlayer _lionPlayer = AudioPlayer();
  final AudioPlayer _sniperPlayer = AudioPlayer();

  Timer? _sniperTimer;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.85, curve: Curves.easeInOut));
    _scaleAnimation = Tween<double>(begin: 0.62, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
    _startCinematicSequence();
  }

  void _startCinematicSequence() {
    _playAsset(_lionPlayer, 'lion.mp3');
    _sniperTimer = Timer(const Duration(milliseconds: 1500), () => _playAsset(_sniperPlayer, 'sniper.mp3'));
    _navigationTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) Navigator.of(context).pushReplacement(_cinematicRoute(const LoginScreen()));
    });
  }

  Future<void> _playAsset(AudioPlayer player, String fileName) async {
    try {
      await player.setReleaseMode(ReleaseMode.stop);
      await player.play(AssetSource(fileName));
    } catch (_) {}
  }

  @override
  void dispose() {
    _sniperTimer?.cancel();
    _navigationTimer?.cancel();
    _controller.dispose();
    _lionPlayer.dispose();
    _sniperPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.matteBlack,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 126, height: 126,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [Color(0xFF1C1912), AppColors.matteBlack]),
                    border: Border.all(color: AppColors.gold, width: 1.8),
                    boxShadow: [BoxShadow(color: AppColors.gold.withAlpha(75), blurRadius: 36, spreadRadius: 2)],
                  ),
                  alignment: Alignment.center,
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(colors: [AppColors.goldBright, AppColors.gold]).createShader(bounds),
                    child: Text('Q', style: GoogleFonts.cairo(fontSize: 68, fontWeight: FontWeight.w800, color: Colors.white, height: 1.0)),
                  ),
                ),
                const SizedBox(height: 26),
                Text('QnnaS shat', style: GoogleFonts.cairo(fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.gold, letterSpacing: 2.0)),
                const SizedBox(height: 6),
                Text('PRIVATE VIP LOUNGE', style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 3.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. LOGIN SCREEN (With Music Toggle)
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _privacyAccepted = false;
  bool _isMusicPlaying = true;

  void _toggleMusic() {
    setState(() {
      _isMusicPlaying = !_isMusicPlaying;
      if (_isMusicPlaying) {
        bgmPlayer.resume();
      } else {
        bgmPlayer.pause();
      }
    });
  }

  void _handleGoogleSignIn() {
    if (!_privacyAccepted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please accept the Privacy Policy to enter.')));
      return;
    }
    Navigator.of(context).pushReplacement(_cinematicRoute(const MainShellScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.matteBlack,
      body: Stack(
        children: [
          // خلفية متدرجة
          Positioned(
            top: -90, right: -60,
            child: Container(
              width: 280, height: 280,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.gold.withAlpha(48), AppColors.matteBlack.withAlpha(0)])),
            ),
          ),
          // زرار إيقاف/تشغيل الموسيقى
          Positioned(
            top: 50, right: 20,
            child: IconButton(
              onPressed: _toggleMusic,
              icon: Icon(_isMusicPlaying ? Icons.music_note : Icons.music_off, color: AppColors.gold, size: 30),
              tooltip: _isMusicPlaying ? 'Pause Music' : 'Play Music',
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 34),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: LinearGradient(
                          colors: [const Color(0xFF1B1914).withAlpha(205), AppColors.surfaceDark.withAlpha(190)],
                        ),
                        border: Border.all(color: AppColors.gold.withAlpha(115), width: 1.0),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(160), blurRadius: 32, offset: const Offset(0, 16))],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Welcome to QnnaS shat', textAlign: TextAlign.center, style: GoogleFonts.cairo(fontSize: 25, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const SizedBox(height: 30),
                          ElevatedButton.icon(
                            onPressed: _handleGoogleSignIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _privacyAccepted ? AppColors.gold : AppColors.gold.withAlpha(195),
                              foregroundColor: AppColors.matteBlack,
                              minimumSize: const Size(double.infinity, 54),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                            label: Text('Sign in with Google', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Checkbox(
                                value: _privacyAccepted,
                                activeColor: AppColors.gold,
                                checkColor: AppColors.matteBlack,
                                onChanged: (val) => setState(() => _privacyAccepted = val ?? false),
                              ),
                              Expanded(
                                child: Text('I agree to the VIP Privacy Charter & Terms.', style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textMuted)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 3. MAIN SHELL (Home & Chat with Music Toggle)
// ============================================================================

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});
  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  bool _isMusicPlaying = true;

  void _toggleMusic() {
    setState(() {
      _isMusicPlaying = !_isMusicPlaying;
      if (_isMusicPlaying) {
        bgmPlayer.resume();
      } else {
        bgmPlayer.pause();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QnnaS shat'),
        actions: [
          IconButton(
            onPressed: _toggleMusic,
            icon: Icon(_isMusicPlaying ? Icons.music_note : Icons.music_off, color: AppColors.gold),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [HomeScreen(), Center(child: Text('Groups')), Center(child: Text('Profile'))],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.surfaceCard,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.textMuted,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.group_outlined), label: 'Groups'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        return Card(
          color: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AppColors.gold.withAlpha(40))),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: AppColors.gold, child: Text('Q${index + 1}', style: const TextStyle(color: AppColors.matteBlack))),
            title: Text('VIP Agent ${index + 1}', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            subtitle: Text('Secure message...', style: GoogleFonts.cairo(color: AppColors.textMuted)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.gold),
            onTap: () => Navigator.push(context, _cinematicRoute(const ChatScreen())),
          ),
        );
      },
    );
  }
}

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VIP Agent 1')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildMessage('Hello, is this secure?', false),
                _buildMessage('Yes, fully encrypted.', true),
              ],
            ),
          ),
          TextField(
            decoration: InputDecoration(
              hintText: 'Type a message...',
              filled: true,
              fillColor: AppColors.surfaceCard,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, bool isSender) {
    return Align(
      alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSender ? AppColors.gold : AppColors.receiverGrey,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(text, style: GoogleFonts.cairo(color: isSender ? AppColors.matteBlack : AppColors.textPrimary)),
      ),
    );
  }
}
