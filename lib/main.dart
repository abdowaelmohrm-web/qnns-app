import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';

late final AudioPlayer bgmPlayer;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (_) {}

  bgmPlayer = AudioPlayer();
  try {
    await bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await bgmPlayer.setVolume(0.4);
    await bgmPlayer.play(AssetSource('track.mp3'));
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

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.85, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.62, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
    _navigationTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(_cinematicRoute(const LoginScreen()));
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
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
                  width: 126,
                  height: 126,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1C1912), AppColors.matteBlack],
                    ),
                    border: Border.all(color: AppColors.gold, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withAlpha(75),
                        blurRadius: 36,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppColors.goldBright, AppColors.gold],
                    ).createShader(bounds),
                    child: Text(
                      'Q',
                      style: GoogleFonts.cairo(
                        fontSize: 68,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'QnnaS shat',
                  style: GoogleFonts.cairo(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'PRIVATE VIP LOUNGE',
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                    letterSpacing: 3.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. LOGIN SCREEN (Google Sign-In + Anonymous Sign-In + Music Toggle)
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool _privacyAccepted = false;
  bool _isMusicPlaying = true;
  bool _isSigningIn = false;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _checkPrivacy() {
    if (!_privacyAccepted) {
      _showMessage('Please accept the Privacy Policy to enter.');
      return false;
    }
    return true;
  }

  Future<void> _toggleMusic() async {
    final nextState = !_isMusicPlaying;
    setState(() => _isMusicPlaying = nextState);
    try {
      if (nextState) {
        await bgmPlayer.resume();
      } else {
        await bgmPlayer.pause();
      }
    } catch (_) {}
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isSigningIn || !_checkPrivacy()) return;

    setState(() => _isSigningIn = true);
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _showMessage('Google Sign-In was cancelled.');
        return;
      }

      try {
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
      } catch (_) {}

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        _cinematicRoute(MainShellScreen(userAccount: googleUser)),
      );
    } catch (e) {
      _showMessage('Google Sign-In failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  Future<void> _handleAnonymousSignIn() async {
    if (_isSigningIn || !_checkPrivacy()) return;

    setState(() => _isSigningIn = true);
    try {
      await FirebaseAuth.instance.signInAnonymously();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        _cinematicRoute(const MainShellScreen(isAnonymous: true)),
      );
    } catch (e) {
      _showMessage('Anonymous Sign-In failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.matteBlack,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withAlpha(48),
                    AppColors.matteBlack.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              onPressed: _toggleMusic,
              icon: Icon(
                _isMusicPlaying ? Icons.music_note : Icons.music_off,
                color: AppColors.gold,
                size: 30,
              ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 34,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF1B1914).withAlpha(205),
                            AppColors.surfaceDark.withAlpha(190),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.gold.withAlpha(115),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(160),
                            blurRadius: 32,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Welcome to QnnaS shat',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton.icon(
                            onPressed: _isSigningIn ? null : _handleGoogleSignIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _privacyAccepted
                                  ? AppColors.gold
                                  : AppColors.gold.withAlpha(195),
                              foregroundColor: AppColors.matteBlack,
                              minimumSize: const Size(double.infinity, 54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: _isSigningIn
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: AppColors.matteBlack,
                                    ),
                                  )
                                : const Icon(Icons.g_mobiledata_rounded, size: 30),
                            label: Text(
                              _isSigningIn ? 'Signing in...' : 'Sign in with Google',
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed:
                                _isSigningIn ? null : _handleAnonymousSignIn,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.gold,
                              side: BorderSide(
                                color: AppColors.gold.withAlpha(160),
                              ),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.visibility_off_outlined),
                            label: Text(
                              'Continue as Guest',
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Checkbox(
                                value: _privacyAccepted,
                                activeColor: AppColors.gold,
                                checkColor: AppColors.matteBlack,
                                onChanged: (val) => setState(
                                  () => _privacyAccepted = val ?? false,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'I agree to the VIP Privacy Charter & Terms.',
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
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
// 3. MAIN SHELL (Home, Groups & Profile with Music Toggle)
// ============================================================================

class MainShellScreen extends StatefulWidget {
  final GoogleSignInAccount? userAccount;
  final bool isAnonymous;

  const MainShellScreen({
    super.key,
    this.userAccount,
    this.isAnonymous = false,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  bool _isMusicPlaying = true;

  Future<void> _toggleMusic() async {
    final nextState = !_isMusicPlaying;
    setState(() => _isMusicPlaying = nextState);
    try {
      if (nextState) {
        await bgmPlayer.resume();
      } else {
        await bgmPlayer.pause();
      }
    } catch (_) {}
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushReplacement(_cinematicRoute(const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.userAccount?.displayName ??
        (widget.isAnonymous ? 'Guest Member' : 'VIP Member');
    final userEmail = widget.userAccount?.email ??
        (widget.isAnonymous
            ? 'Anonymous session'
            : 'Signed in with Google');

    return Scaffold(
      appBar: AppBar(
        title: const Text('QnnaS shat'),
        actions: [
          IconButton(
            onPressed: _toggleMusic,
            icon: Icon(
              _isMusicPlaying ? Icons.music_note : Icons.music_off,
              color: AppColors.gold,
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const HomeScreen(),
          const Center(child: Text('Groups')),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.gold,
                    backgroundImage: widget.userAccount?.photoUrl != null
                        ? NetworkImage(widget.userAccount!.photoUrl!)
                        : null,
                    child: widget.userAccount?.photoUrl == null
                        ? Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : 'Q',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.matteBlack,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    userName,
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout, color: AppColors.gold),
                    label: Text(
                      'Sign out',
                      style: GoogleFonts.cairo(color: AppColors.gold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.gold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.surfaceCard,
        selectedItemColor: AppColors.gold,
        unselectedItemColor: AppColors.textMuted,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            label: 'Groups',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: AppColors.gold.withAlpha(40)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.gold,
              child: Text(
                'Q${index + 1}',
                style: const TextStyle(color: AppColors.matteBlack),
              ),
            ),
            title: Text(
              'VIP Agent ${index + 1}',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Secure message...',
              style: GoogleFonts.cairo(color: AppColors.textMuted),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.gold,
            ),
            onTap: () =>
                Navigator.push(context, _cinematicRoute(const ChatScreen())),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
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
        child: Text(
          text,
          style: GoogleFonts.cairo(
            color: isSender ? AppColors.matteBlack : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
