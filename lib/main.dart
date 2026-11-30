import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';

// الألوان الفخمة (أسود مطفي وذهبي)
const Color matteBlack = Color(0xFF121212);
const Color darkGrey = Color(0xFF1E1E1E);
const Color goldColor = Color(0xFFD4AF37);
const Color lightGold = Color(0xFFF3E5AB);

void main() => runApp(const QnnaSApp());

class QnnaSApp extends StatelessWidget {
  const QnnaSApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QnnaS shat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: matteBlack,
        primaryColor: goldColor,
        textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme).apply(
          bodyColor: Colors.white,
          displayColor: goldColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: matteBlack,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: goldColor),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// 1. شاشة البداية (Splash Screen)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: goldColor, width: 2),
                ),
                child: const Text(
                  'Q',
                  style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: goldColor),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'QnnaS shat',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: goldColor, letterSpacing: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 2. شاشة تسجيل الدخول
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _storage = const FlutterSecureStorage();
  bool _loading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(serverClientId: 'حط_الويب_كلينت_ايدي_هنا_بعدين');
      final GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) return;

      final auth = await account.authentication;
      final idToken = auth.idToken;

      final res = await http.post(
        Uri.parse('https://حط-رابط-الباك-اند-هنا.onrender.com/auth/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idToken': idToken}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        await _storage.write(key: 'access_token', value: data['accessToken']);
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.redAccent));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            const Icon(Icons.lock_person, size: 80, color: goldColor),
            const SizedBox(height: 20),
            const Text('مرحباً بك في QnnaS shat', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('دردشة مجهولة، آمنة، وفخمة.', style: TextStyle(color: Colors.grey)),
            const Spacer(),
            _loading
                ? const CircularProgressIndicator(color: goldColor)
                : InkWell(
                    onTap: _signInWithGoogle,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: goldColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.g_mobiledata, color: matteBlack, size: 30),
                          SizedBox(width: 10),
                          Text('تسجيل الدخول باستخدام Google', style: TextStyle(color: matteBlack, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

// 3. الشاشة الرئيسية (قائمة الدردشات)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QnnaS shat', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: ListView(
        children: [
          _buildChatTile('QnnaS-4D0D', 'مرحباً، كيف الحال؟', '10:30 ص', true),
          _buildChatTile('QnnaS-9X2A', 'تم إرسال الصورة.', 'أمس', false),
          _buildChatTile('مجموعة الشلة', 'أحمد: يلا نتجمع بكرة', 'أمس', false),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: goldColor,
        child: const Icon(Icons.chat, color: matteBlack),
      ),
    );
  }

  Widget _buildChatTile(String name, String msg, String time, bool unread) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: darkGrey,
        child: Text(name.substring(0, 1), style: const TextStyle(color: goldColor)),
      ),
      title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(msg, style: TextStyle(color: unread ? goldColor : Colors.grey)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          if (unread)
            Container(
              margin: const EdgeInsets.only(top: 5),
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: goldColor, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
