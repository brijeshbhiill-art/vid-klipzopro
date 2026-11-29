import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF061B24),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const VidKlipzoApp());
}

class UnityDownloadAdController {
  static const String androidGameId = 'YOUR_UNITY_ANDROID_GAME_ID';
  static const String videoAdPlacementId = 'Rewarded_Android';

  bool _isInitialized = false;
  bool _isAdLoaded = false;

  Future<void> initAndLoadAd({bool testMode = true}) async {
    await UnityAds.init(
      gameId: androidGameId,
      testMode: testMode,
      onComplete: () {
        _isInitialized = true;
        loadVideoAd();
      },
      onFailed: (error, message) {
        _isInitialized = false;
        debugPrint('UnityAds init failed: $error - $message');
      },
    );
  }

  Future<void> loadVideoAd() async {
    await UnityAds.load(
      placementId: videoAdPlacementId,
      onComplete: (placementId) {
        _isAdLoaded = true;
      },
      onFailed: (placementId, error, message) {
        _isAdLoaded = false;
        debugPrint('UnityAds load failed ($placementId): $error - $message');
      },
    );
  }

  Future<void> handleDownloadWithAd({
    required bool isProUser,
    required VoidCallback startDownloadNow,
    required void Function(String msg) onNotify,
  }) async {
    if (isProUser) {
      startDownloadNow();
      return;
    }

    if (!_isInitialized) {
      await initAndLoadAd();
    }

    if (!_isAdLoaded) {
      await loadVideoAd();
    }

    if (!_isAdLoaded) {
      onNotify('विज्ञापन अभी लोड नहीं हुआ है, डाउनलोड शुरू किया जा रहा है...');
      startDownloadNow();
      return;
    }

    _isAdLoaded = false;

    await UnityAds.showVideoAd(
      placementId: videoAdPlacementId,
      onStart: (placementId) {
        onNotify('विज्ञापन चल रहा है, पूरा होते ही डाउनलोड शुरू होगा...');
      },
      onComplete: (placementId) {
        loadVideoAd();
        startDownloadNow();
      },
      onSkipped: (placementId) {
        loadVideoAd();
        startDownloadNow();
      },
      onFailed: (placementId, error, message) {
        debugPrint('UnityAds show failed: $error - $message');
        loadVideoAd();
        startDownloadNow();
      },
      onClick: (placementId) {},
    );
  }
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vid Klipzo Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF061B24),
        primaryColor: const Color(0xFF00E5FF),
      ),
      home: const AuthGateScreen(),
    );
  }
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _loading = true;
  bool _isLoggedIn = false;
  String _savedName = 'User_Klipzo';
  String _savedEmail = 'user@example.com';

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      _savedName = prefs.getString('user_name') ?? 'User_Klipzo';
      _savedEmail = prefs.getString('user_email') ?? 'user@example.com';
      _loading = false;
    });
  }

  Future<void> _onAuthSuccess(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
    setState(() {
      _savedName = name;
      _savedEmail = email;
      _isLoggedIn = true;
    });
  }

  Future<void> _onLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
        ),
      );
    }

    if (!_isLoggedIn) {
      return AuthScreen(onAuthSuccess: _onAuthSuccess);
    }

    return MainShellScreen(
      initialName: _savedName,
      initialEmail: _savedEmail,
      onLogout: _onLogout,
    );
  }
}

class AuthScreen extends StatefulWidget {
  final Future<void> Function(String name, String email) onAuthSuccess;

  const AuthScreen({super.key, required this.onAuthSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUpMode = true;
  bool _obscurePassword = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _submit() async {
    final email = _emailController.text.trim();
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF061B24),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const VidKlipzoApp());
}

class UnityDownloadAdController {
  static const String androidGameId = 'YOUR_UNITY_ANDROID_GAME_ID';
  static const String videoAdPlacementId = 'Rewarded_Android';

  bool _isInitialized = false;
  bool _isAdLoaded = false;

  Future<void> initAndLoadAd({bool testMode = true}) async {
    await UnityAds.init(
      gameId: androidGameId,
      testMode: testMode,
      onComplete: () {
        _isInitialized = true;
        loadVideoAd();
      },
      onFailed: (error, message) {
        _isInitialized = false;
        debugPrint('UnityAds init failed: $error - $message');
      },
    );
  }

  Future<void> loadVideoAd() async {
    await UnityAds.load(
      placementId: videoAdPlacementId,
      onComplete: (placementId) {
        _isAdLoaded = true;
      },
      onFailed: (placementId, error, message) {
        _isAdLoaded = false;
        debugPrint('UnityAds load failed ($placementId): $error - $message');
      },
    );
  }

  Future<void> handleDownloadWithAd({
    required bool isProUser,
    required VoidCallback startDownloadNow,
    required void Function(String msg) onNotify,
  }) async {
    if (isProUser) {
      startDownloadNow();
      return;
    }

    if (!_isInitialized) {
      await initAndLoadAd();
    }

    if (!_isAdLoaded) {
      await loadVideoAd();
    }

    if (!_isAdLoaded) {
      onNotify('विज्ञापन अभी लोड नहीं हुआ है, डाउनलोड शुरू किया जा रहा है...');
      startDownloadNow();
      return;
    }

    _isAdLoaded = false;

    await UnityAds.showVideoAd(
      placementId: videoAdPlacementId,
      onStart: (placementId) {
        onNotify('विज्ञापन चल रहा है, पूरा होते ही डाउनलोड शुरू होगा...');
      },
      onComplete: (placementId) {
        loadVideoAd();
        startDownloadNow();
      },
      onSkipped: (placementId) {
        loadVideoAd();
        startDownloadNow();
      },
      onFailed: (placementId, error, message) {
        debugPrint('UnityAds show failed: $error - $message');
        loadVideoAd();
        startDownloadNow();
      },
      onClick: (placementId) {},
    );
  }
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vid Klipzo Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF061B24),
        primaryColor: const Color(0xFF00E5FF),
      ),
      home: const AuthGateScreen(),
    );
  }
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _loading = true;
  bool _isLoggedIn = false;
  String _savedName = 'User_Klipzo';
  String _savedEmail = 'user@example.com';

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      _savedName = prefs.getString('user_name') ?? 'User_Klipzo';
      _savedEmail = prefs.getString('user_email') ?? 'user@example.com';
      _loading = false;
    });
  }

  Future<void> _onAuthSuccess(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
    setState(() {
      _savedName = name;
      _savedEmail = email;
      _isLoggedIn = true;
    });
  }

  Future<void> _onLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
        ),
      );
    }

    if (!_isLoggedIn) {
      return AuthScreen(onAuthSuccess: _onAuthSuccess);
    }

    return MainShellScreen(
      initialName: _savedName,
      initialEmail: _savedEmail,
      onLogout: _onLogout,
    );
  }
}

class AuthScreen extends StatefulWidget {
  final Future<void> Function(String name, String email) onAuthSuccess;

  const AuthScreen({super.key, required this.onAuthSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUpMode = true;
  bool _obscurePassword = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _submit() async {
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if ((_isSignUpMode && name.isEmpty) || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('कृपया सभी फ़ील्ड भरें।'),
          backgroundColor: Color(0xFF0B2E3C),
        ),
      );
      return;
    }

    final finalName = _isSignUpMode
        ? name
        : (email.contains('@') ? email.split('@').first : email);

    await widget.onAuthSuccess(finalName, email);
  }

  Widget _neonTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0B2D39).withOpacity(0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withOpacity(0.18),
            blurRadius: 10,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          prefixIcon: Icon(icon, color: const Color(0xFF00E5FF)),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white60,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF041822),
              Color(0xFF093140),
              Color(0xFF03131B),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                      children: [
                        TextSpan(
                          text: 'Vid Klipzo ',
                          style: TextStyle(
                            color: Color(0xFF00E5FF),
                            shadows: [
                              Shadow(color: Color(0xFF00E5FF), blurRadius: 14)
                            ],
                          ),
                        ),
                        TextSpan(
                          text: 'Pro',
                          style: TextStyle(
                            color: Color(0xFF2979FF),
                            shadows: [
                              Shadow(color: Color(0xFF2979FF), blurRadius: 14)
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
                    ).createShader(bounds),
                    child: Text(
                      _isSignUpMode ? 'Create Account' : 'Welcome Back!',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSignUpMode
                        ? 'Sign Up for Your Account'
                        : 'Sign In to Your Account',
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  if (_isSignUpMode)
                    _neonTextField(
                      controller: _nameController,
                      hint: 'Full Name',
                      icon: Icons.person_outline_rounded,
                    ),
                  _neonTextField(
                    controller: _emailController,
                    hint: 'Email or Phone',
                    icon: Icons.mail_outline_rounded,
                  ),
                  _neonTextField(
                    controller: _passwordController,
                    hint: 'Password',
                    icon: Icons.lock_outline_rounded,
                    isPassword: true,
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _submit,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E5FF).withOpacity(0.45),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isSignUpMode ? 'Sign Up' : 'Login',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      setState(() => _isSignUpMode = !_isSignUpMode);
                    },
                    child: Text(
                      _isSignUpMode
                          ? 'Already have an account? Log In'
                          : "Don't have an account? Sign Up",
                      style: const TextStyle(
                        color: Color(0xFF80D8FF),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
    final pass = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if ((_isSignUpMode && name.isEmpty) || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('कृपया सभी फ़ील्ड भरें।'),
          backgroundColor: Color(0xFF0B2E3C),
        ),
      );
      return;
    }

    final finalName = _isSignUpMode
        ? name
        : (email.contains('@') ? email.split('@').first : email);

    await widget.onAuthSuccess(finalName, email);
  }

  Widget _neonTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0B2D39).withOpacity(0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withOpacity(0.18),
            blurRadius: 10,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          prefixIcon: Icon(icon, color: const Color(0xFF00E5FF)),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white60,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
  width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF041822),
              Color(0xFF093140),
              Color(0xFF03131B),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                      children: [
                        TextSpan(
                          text: 'Vid Klipzo ',
                          style: TextStyle(
                            color: Color(0xFF00E5FF),
                            shadows: [
                              Shadow(color: Color(0xFF00E5FF), blurRadius: 14)
                            ],
                          ),
                        ),
                        TextSpan(
                          text: 'Pro',
                          style: TextStyle(
                            color: Color(0xFF2979FF),
                            shadows: [
                              Shadow(color: Color(0xFF2979FF), blurRadius: 14)
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
                    ).createShader(bounds),
                    child: Text(
                      _isSignUpMode ? 'Create Account' : 'Welcome Back!',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSignUpMode
                        ? 'Sign Up for Your Account'
                        : 'Sign In to Your Account',
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  if (_isSignUpMode)
class MainShellScreen extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final Future<void> Function() onLogout;

  const MainShellScreen({
    super.key,
    required this.initialName,
    required this.initialEmail,
    required this.onLogout,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final UnityDownloadAdController _adController = UnityDownloadAdController();

  int _currentIndex = 0;
  bool _isProUser = false;
  bool _wifiOnly = true;
  late String _userName;
  late String _userEmail;
  String _downloadQuality = '4K';
  String _language = 'English';
  String _photoLabel = 'Custom Photo';

  final List> _historyItems = [
    {'title': 'Dance Reel', 'duration': '00:14', 'color': '0xFF00E5FF'},
    {'title': 'Mountain View', 'duration': '02:30', 'color': '0xFF2979FF'},
    {'title': 'Acoustic Session', 'duration': '01:45', 'color': '0xFF00E676'},
    {'title': 'Sunset Walk', 'duration': '02:10', 'color': '0xFFFFAB00'},
  ];

  final List> _downloadedVideos = [
    {
      'title': 'dj p shorts.mp4',
      'meta': '360p | 2.59MB',
      'duration': '00:22',
      'badge': 'Downloaded',
      'accent': '0xFF00E5FF',
    },
    {
      'title': 'VID20261122141525.mp4',
      'meta': '1080p | 17.96MB',
      'duration': '00:08',
      'badge': 'Downloaded',
      'accent': '0xFFFFC107',
    },
    {
      'title': 'City Streets Parkour - 4K',
      'meta': '4K MP4 | 112.40MB',
      'duration': '33:45',
      'badge': 'Folder',
      'accent': '0xFF40C4FF',
    },
  ];

  @override
  void initState() {
    super.initState();
    _userName = widget.initialName;
    _userEmail = widget.initialEmail;
    _adController.initAndLoadAd(testMode: true);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF0B2E3C),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addVideoToDownloads(String name) {
    if (!mounted) return;
    setState(() {
      _downloadedVideos.insert(0, {
        'title': name.endsWith('.mp4') ? name : '$name.mp4',
        'meta': '$_downloadQuality | 24.50MB',
        'duration': '01:30',
        'badge': 'Downloaded',
        'accent': '0xFF00E5FF',
      });
    });
    _showSnack('"$name" डाउनलोड सूची में जोड़ा गया और डाउनलोड शुरू हो गया।');
  }

  Future<void> _requestDownload(String name) async {
    await _adController.handleDownloadWithAd(
      isProUser: _isProUser,
      onNotify: _showSnack,
      startDownloadNow: () => _addVideoToDownloads(name),
    );
  }

  void _openProSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF08222E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vid Klipzo PRO • ₹150/माह',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFC107),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '• 3 दिन का फ़्री ट्रायल\n• बिना विज्ञापन (Ad-Free) डाउनलोड और Feed\n• अनलिमिटेड 4K वीडियो और MP3 डाउनलोड',
              style: TextStyle(height: 1.5, color: Colors.white70),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  setState(() => _isProUser = true);
                  Navigator.pop(ctx);
                  _showSnack('PRO सक्रिय हो गया — विज्ञापन बंद कर दिए गए हैं।');
                },
                child: const Text(
                  '3-दिन फ़्री ट्रायल / ₹150 PRO चालू करें',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editNameDialog() {
    final controller = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF08222E),
        title: const Text('नाम बदलें'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'नया नाम लिखें'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('रद्द करें'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('user_name', newName);
                setState(() => _userName = newName);
                _showSnack('प्रोफ़ाइल नाम अपडेट हो गया।');
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('सेव करें'),
          ),
        ],
      ),
    );
  }

  void _changePhotoSheet() {
    final presets = [
      'Avatar Cyan',
      'Avatar Gold',
      'Avatar Emerald',
      'Gallery Photo',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF08222E),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'प्रोफ़ाइल फ़ोटो चुनें',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: presets.map((label) {
                return ChoiceChip(
                  label: Text(label),
                  selected: _photoLabel == label,
                  onSelected: (_) {
                    setState(() => _photoLabel = label);
                    Navigator.pop(ctx);
                    _showSnack('प्रोफ़ाइल फ़ोटो बदल दी गई: $label');
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeFeedPage(
        onOpenPro: _openProSheet,
        onDownload: _requestDownload,
        onSelectSocial: (platform) =>
            _showSnack('$platform लिंक मोड तैयार है।'),
        onActionNotice: _showSnack,
      ),
      DownloadsManagerPage(
        isProUser: _isProUser,
        historyItems: _historyItems,
        videos: _downloadedVideos,
        onClearHistory: () {
          setState(() => _historyItems.clear());
          _showSnack('इतिहास साफ़ कर दिया गया।');
        },
        onOpenPro: _openProSheet,
        onDeleteVideo: (index) {
          final removed = _downloadedVideos[index]['title'];
          setState(() => _downloadedVideos.removeAt(index));
          _showSnack('"$removed" हटा दिया गया।');
        },
      ),
      const _SimpleInfoPage(
        title: 'Browser',
        subtitle: 'YouTube, Instagram, Facebook और अन्य वीडियो लिंक खोलें।',
        accentColor: Color(0xFFE040FB),
      ),
      ProfileSettingsPage(
        isProUser: _isProUser,
        userName: _userName,
        userEmail: _userEmail,
        photoLabel: _photoLabel,
        downloadQuality: _downloadQuality,
        wifiOnly: _wifiOnly,
        language: _language,
        onEditName: _editNameDialog,
        onChangePhoto: _changePhotoSheet,
        onOpenPro: _openProSheet,
        onToggleQuality: () {
          setState(() {
            _downloadQuality = _downloadQuality == '4K' ? '1080p' : '4K';
          });
          _showSnack('Download Quality: $_downloadQuality');
        },
        onToggleWifi: (val) {
          setState(() => _wifiOnly = val);
          _showSnack(
              val ? 'Wi-Fi Only Download ON' : 'Mobile Data + Wi-Fi Download');
        },
        onClearCache: () => _showSnack('Cache साफ़ कर दिया गया।'),
        onToggleLanguage: () {
          setState(() {
            _language = _language == 'English' ? 'हिन्दी' : 'English';
          });
          _showSnack('भाषा बदली गई: $_language');
        },
        onLogout: () async => await widget.onLogout(),
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF051923),
              Color(0xFF082C3A),
              Color(0xFF04141C),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: _buildColorfulBottomNav(),
    );
  }

  Widget _buildColorfulBottomNav() {
    final items = [
      {'label': 'Home', 'icon': Icons.home_rounded, 'color': const Color(0xFF00E5FF)},
      {'label': 'Downloads', 'icon': Icons.download_rounded, 'color': const Color(0xFF2979FF)},
      {'label': 'Browser', 'icon': Icons.language_rounded, 'color': const Color(0xFFE040FB)},
      {'label': 'Profile', 'icon': Icons.person_outline_rounded, 'color': const Color(0xFFFFB300)},
    ];

    return Container(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF061A23).withOpacity(0.96),
        border: const Border(
          top: BorderSide(color: Color(0xFF144B5E), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final active = _currentIndex == index;
          final color = items[index]['color'] as Color;
          final icon = items[index]['icon'] as IconData;
          final label = items[index]['label'] as String;

          return GestureDetector(
            onTap: () => setState(() => _currentIndex = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(active ? 0.25 : 0.12),
                    border: Border.all(
                      color: color.withOpacity(active ? 1.0 : 0.65),
                      width: active ? 2.2 : 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(active ? 0.55 : 0.22),
                        blurRadius: active ? 14 : 7,
                      ),
                    ],
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    color: active ? color : Colors.white70,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class HomeFeedPage extends StatefulWidget {
  final VoidCallback onOpenPro;
  final Future<void> Function(String title) onDownload;
  final void Function(String platform) onSelectSocial;
  final void Function(String msg) onActionNotice;

  const HomeFeedPage({
    super.key,
    required this.onOpenPro,
    required this.onDownload,
    required this.onSelectSocial,
    required this.onActionNotice,
  });

  @override
  State<HomeFeedPage> createState() => _HomeFeedPageState();
}

class _HomeFeedPageState extends State<HomeFeedPage> {
  final TextEditingController _linkController = TextEditingController();

  final List> _feedVideos = [
    {
      'title': 'Canyon Gold Rush - 4K',
      'duration': '3:45',
      'accent': '0xFF00E5FF',
    },
    {
      'title': 'Urban Athlete - 1M Views',
      'duration': '2:30',
      'accent': '0xFFFFAB00',
    },
    {
      'title': 'Mountain Biking Extreme',
      'duration': '10:22',
      'accent': '0xFF00E676',
    },
  ];

  Widget _buildEightActionRow(String title) {
    final actions = [
      {'label': 'Like', 'icon': Icons.favorite_border_rounded, 'color': const Color(0xFFFF2E93), 'filled': false},
      {'label': 'Comment', 'icon': Icons.chat_bubble_outline_rounded, 'color': const Color(0xFF00E5FF), 'filled': false},
      {'label': 'Audio', 'icon': Icons.headphones_rounded, 'color': const Color(0xFFAA00FF), 'filled': false},
      {'label': 'Download', 'icon': Icons.download_rounded, 'color': const Color(0xFFFF2E93), 'filled': true},
      {'label': 'Save', 'icon': Icons.bookmark_border_rounded, 'color': const Color(0xFFFFC107), 'filled': false},
      {'label': '4K HD', 'icon': null, 'color': const Color(0xFFFFC107), 'filled': false},
      {'label': 'Speed', 'icon': Icons.speed_rounded, 'color': const Color(0xFFFF5252), 'filled': false},
      {'label': 'Loop', 'icon': Icons.repeat_rounded, 'color': const Color(0xFF00E5FF), 'filled': false},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: actions.map((act) {
            final color = act['color'] as Color;
            final label = act['label'] as String;
            final filled = act['filled'] as bool;
            final icon = act['icon'] as IconData?;

            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () async {
                  if (label == 'Download') {
                    await widget.onDownload(title);
                  } else {
                    widget.onActionNotice('$label ($title)');
                  }
                },
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: filled
                            ? const LinearGradient(
                                colors: [Color(0xFFFF2E93), Color(0xFF00E5FF)],
                              )
                            : null,
                        color: filled ? null : const Color(0xFF092330),
                        border: Border.all(color: color, width: 1.8),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.45),
                            blurRadius: 9,
                          ),
                        ],
                      ),
                      child: Center(
                        child: icon != null
                            ? Icon(
                                icon,
                                color: filled ? Colors.white : color,
                                size: 20,
                              )
                            : Text(
                                '4K',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      label,
                      style: const TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final socials = [
      {'name': 'YouTube', 'icon': Icons.play_arrow_rounded, 'color': const Color(0xFFFF3D00)},
      {'name': 'Instagram', 'icon': Icons.camera_alt_outlined, 'color': const Color(0xFFFF2E93)},
      {'name': 'Facebook', 'icon': Icons.facebook_rounded, 'color': const Color(0xFF2979FF)},
      {'name': 'X', 'icon': Icons.close_rounded, 'color': const Color(0xFF90A4AE)},
      {'name': 'Vimeo', 'icon': Icons.videocam_rounded, 'color': const Color(0xFF00E5FF)},
      {'name': 'Custom Link', 'icon': Icons.link_rounded, 'color': const Color(0xFF64B5F6)},
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
                children: [
                  TextSpan(
                    text: 'Vid ',
                    style: TextStyle(
                      color: Color(0xFF2979FF),
                      shadows: [Shadow(color: Color(0xFF2979FF), blurRadius: 12)],
                    ),
                  ),
                  TextSpan(
                    text: 'Klipzo',
                    style: TextStyle(
                      color: Color(0xFF00E5FF),
                      shadows: [Shadow(color: Color(0xFF00E5FF), blurRadius: 12)],
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: widget.onOpenPro,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1A0A),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFFC107), width: 1.4),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 18),
                    SizedBox(width: 5),
                    Text(
                      'PRO ₹150',
                      style: TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF092531).withOpacity(0.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.55)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _linkController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Paste video link here...',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF092D3B),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF00E5FF), width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onPressed: () async {
                  final text = _linkController.text.trim();
                  final target = text.isEmpty ? 'Video Clip' : text;
                  _linkController.clear();
                  await widget.onDownload(target);
                },
                child: const Text('Download'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: socials.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, idx) {
              final item = socials[idx];
              final color = item['color'] as Color;
              return GestureDetector(
                onTap: () => widget.onSelectSocial(item['name'] as String),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withOpacity(0.18),
                        border: Border.all(color: color, width: 1.8),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.45),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['name'] as String,
                      style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        ..._feedVideos.map((vid) {
          final accent = Color(int.parse(vid['accent']!));
          final title = vid['title']!;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF08222E),
              borderRadius: BorderRadius.circular(14),
              border: Border(
                top: BorderSide(color: accent, width: 2),
                bottom: BorderSide(color: accent, width: 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      height: 190,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        gradient: LinearGradient(
                          colors: [
                            accent.withOpacity(0.32),
                            const Color(0xFF0A2A38),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          size: 56,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          vid['duration']!,
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                ),
                _buildEightActionRow(title),
              ],
            ),
          );
        }),
      ],
    );
  }
}
class DownloadsManagerPage extends StatefulWidget {
  final bool isProUser;
  final List> historyItems;
  final List> videos;
  final VoidCallback onClearHistory;
  final VoidCallback onOpenPro;
  final void Function(int index) onDeleteVideo;

  const DownloadsManagerPage({
    super.key,
    required this.isProUser,
    required this.historyItems,
    required this.videos,
    required this.onClearHistory,
    required this.onOpenPro,
    required this.onDeleteVideo,
  });

  @override
  State<DownloadsManagerPage> createState() => _DownloadsManagerPageState();
}

class _DownloadsManagerPageState extends State<DownloadsManagerPage> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      {'label': 'वीडियो', 'icon': Icons.videocam_rounded, 'color': const Color(0xFF00E676)},
      {'label': 'फ़ोल्डर', 'icon': Icons.folder_rounded, 'color': const Color(0xFF2979FF)},
      {'label': 'प्लेलिस्ट', 'icon': Icons.queue_music_rounded, 'color': const Color(0xFFE040FB)},
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Downloads',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                color: Color(0xFF00E5FF),
                shadows: [Shadow(color: Color(0xFF2979FF), blurRadius: 12)],
              ),
            ),
            GestureDetector(
              onTap: widget.onOpenPro,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1A0A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFC107), width: 1.3),
                ),
                child: const Text(
                  'PRO ₹150  •  12.4 GB Free',
                  style: TextStyle(
                    color: Color(0xFFFFD54F),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'इतिहास',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            GestureDetector(
              onTap: widget.onClearHistory,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3D00).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFF3D00), width: 1.5),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFFF6E40),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        widget.historyItems.isEmpty
            ? Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF08222E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'कोई हालिया इतिहास नहीं बचा है।',
                  style: TextStyle(color: Colors.white54),
                ),
              )
            : SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.historyItems.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final h = widget.historyItems[idx];
                    final c = Color(int.parse(h['color']!));
                    return Container(
                      width: 118,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.withOpacity(0.75)),
                        gradient: LinearGradient(
                          colors: [c.withOpacity(0.28), const Color(0xFF071E28)],
                        ),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.play_arrow_rounded, color: c, size: 22),
                          Text(
                            '▶ ${h['duration']}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(tabs.length, (i) {
                    final color = tabs[i]['color'] as Color;
                    final isSelected = _selectedTab == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTab = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: color.withOpacity(isSelected ? 0.28 : 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: color, width: isSelected ? 2 : 1.2),
                        ),
                        child: Row(
                          children: [
                            Icon(tabs[i]['icon'] as IconData, color: color, size: 16),
                            const SizedBox(width: 5),
                            Text(
                              tabs[i]['label'] as String,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const Icon(Icons.swap_vert_rounded, color: Color(0xFF00E5FF), size: 22),
            const SizedBox(width: 8),
            const Icon(Icons.format_list_bulleted_rounded, color: Color(0xFFFFC107), size: 22),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(widget.videos.length, (index) {
          final v = widget.videos[index];
          final accent = Color(int.parse(v['accent']!));

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF08222E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border(
                    top: BorderSide(color: accent, width: 2),
                    bottom: BorderSide(color: accent, width: 2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 112,
                      height: 68,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: accent.withOpacity(0.6)),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(Icons.play_circle_outline_rounded, color: accent, size: 30),
                          ),
                          Positioned(
                            right: 6,
                            bottom: 5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                v['duration']!,
                                style: const TextStyle(fontSize: 10.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v['title']!,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            v['meta']!,
                            style: const TextStyle(color: Colors.white60, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: accent),
                            ),
                            child: Text(
                              v['badge']!,
                              style: TextStyle(
                                color: accent,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert_rounded, color: accent),
                      color: const Color(0xFF0A2A38),
                      onSelected: (value) {
                        if (value == 'delete') {
                          widget.onDeleteVideo(index);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'play', child: Text('Play')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
              ),
              if (!widget.isProUser && index == 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B2734),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFC107).withOpacity(0.75)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'AD • बिना विज्ञापन डाउनलोड के लिए PRO ₹150 लें',
                          style: TextStyle(fontSize: 12.5, color: Colors.white),
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onOpenPro,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC107),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'PRO',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

class ProfileSettingsPage extends StatelessWidget {
  final bool isProUser;
  final String userName;
  final String userEmail;
  final String photoLabel;
  final String downloadQuality;
  final bool wifiOnly;
  final String language;
  final VoidCallback onEditName;
  final VoidCallback onChangePhoto;
  final VoidCallback onOpenPro;
  final VoidCallback onToggleQuality;
  final ValueChanged<bool> onToggleWifi;
  final VoidCallback onClearCache;
  final VoidCallback onToggleLanguage;
  final Future<void> Function() onLogout;

  const ProfileSettingsPage({
    super.key,
    required this.isProUser,
    required this.userName,
    required this.userEmail,
    required this.photoLabel,
    required this.downloadQuality,
    required this.wifiOnly,
    required this.language,
    required this.onEditName,
    required this.onChangePhoto,
    required this.onOpenPro,
    required this.onToggleQuality,
    required this.onToggleWifi,
    required this.onClearCache,
    required this.onToggleLanguage,
    required this.onLogout,
  });

  Widget _settingTile({
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF08222E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.55), width: 1.3),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.white54, fontSize: 11.5),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: onOpenPro,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1A0A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFC107), width: 1.4),
                ),
                child: const Text(
                  'PRO ₹150',
                  style: TextStyle(
                    color: Color(0xFFFFD54F),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const Text(
              'Profile',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                color: Color(0xFF00E5FF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF08222E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.65), width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0B2E3C),
                          border: Border.all(color: const Color(0xFF00E5FF), width: 2.2),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: Color(0xFF00E5FF),
                          size: 38,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: onChangePhoto,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF00E5FF),
                              border: Border.all(color: const Color(0xFF061B24), width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.black,
                              size: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                userName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00E5FF),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: onEditName,
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Color(0xFF00E5FF),
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$userEmail • $photoLabel',
                          style: const TextStyle(color: Colors.white60, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onOpenPro,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1608),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFC107)),
                  ),
                  child: Center(
                    child: Text(
                      isProUser ? 'PRO Active (₹150/mo)' : 'Upgrade to PRO',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _settingTile(
          icon: Icons.download_rounded,
          color: const Color(0xFF00E5FF),
          title: 'Download Quality (1080p / 4K)',
          trailing: Text(
            downloadQuality,
            style: const TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold),
          ),
          onTap: onToggleQuality,
        ),
        _settingTile(
          icon: Icons.folder_rounded,
          color: const Color(0xFFFFC107),
          title: 'Download Location',
          subtitle: '/storage/emulated/0/Download/VidKlipzo',
        ),
        _settingTile(
          icon: Icons.wifi_rounded,
          color: const Color(0xFF00E5FF),
          title: 'Wi-Fi Only Download',
          trailing: Switch(
            value: wifiOnly,
            activeColor: const Color(0xFF00E5FF),
            onChanged: onToggleWifi,
          ),
        ),
        _settingTile(
          icon: Icons.cleaning_services_rounded,
          color: const Color(0xFFFFC107),
          title: 'Clear Cache',
          onTap: onClearCache,
        ),
        _settingTile(
          icon: Icons.language_rounded,
          color: const Color(0xFF00E5FF),
          title: 'Language',
          trailing: Text(
            language,
            style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold),
          ),
          onTap: onToggleLanguage,
        ),
        _settingTile(
          icon: Icons.help_outline_rounded,
          color: const Color(0xFFFFC107),
          title: 'Help & Support',
        ),
        _settingTile(
          icon: Icons.logout_rounded,
          color: const Color(0xFFFF5252),
          title: 'Log Out',
          onTap: () async => await onLogout(),
        ),
      ],
    );
  }
}

class _SimpleInfoPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;

  const _SimpleInfoPage({
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF08222E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accentColor, width: 1.6),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
