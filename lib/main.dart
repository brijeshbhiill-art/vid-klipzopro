import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const VidKlipzoApp());
}

class AdMobIds {
  static const String homeInterstitialTestId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String flixInterstitialTestId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String bannerTestId = 'ca-app-pub-3940256099942544/6300978111';
}

class AppColors {
  static const Color baseDark = Color(0xFF0A0D14);
  static const Color cardDark = Color(0xFF131826);
  static const Color purpleGlow = Color(0xFF3B185F);
  static const Color blueGlow = Color(0xFF0F3460);
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonPink = Color(0xFFFF2E93);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonPurple = Color(0xFFB537F2);
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vid Klipzo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.baseDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.neonCyan,
          secondary: AppColors.neonPurple,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class TwoToneBackground extends StatelessWidget {
  final Widget child;
  const TwoToneBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.baseDark,
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.9),
          radius: 1.1,
          colors: [AppColors.purpleGlow, AppColors.baseDark],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.85, -0.85),
            radius: 1.0,
            colors: [
              AppColors.blueGlow.withOpacity(0.75),
              Colors.transparent,
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

class VideoItem {
  final String id;
  final String title;
  final String channel;
  final String thumbnail;

  const VideoItem({
    required this.id,
    required this.title,
    required this.channel,
    required this.thumbnail,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'channel': channel,
        'thumbnail': thumbnail,
      };

  factory VideoItem.fromMap(Map<String, dynamic> map) => VideoItem(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        channel: map['channel'] ?? '',
        thumbnail: map['thumbnail'] ?? '',
      );
}
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TwoToneBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: OutlinedButton(
                    onPressed: _goToHome,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.neonCyan),
                      shape: const StadiumBorder(),
                    ),
                    child:
                        const Text('Skip', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Vid Klipzo',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: AppColors.neonCyan,
                    shadows: [Shadow(color: AppColors.neonCyan, blurRadius: 16)],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.neonPurple,
                  ),
                ),
                const SizedBox(height: 6),
                const Text('Sign In to Your Account',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 28),
                TextField(
                  controller: _emailCtrl,
                  decoration: InputDecoration(
                    hintText: 'Email or Phone',
                    filled: true,
                    fillColor: AppColors.cardDark.withOpacity(0.85),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.neonCyan),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.neonCyan, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    filled: true,
                    fillColor: AppColors.cardDark.withOpacity(0.85),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.neonPurple),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppColors.neonPurple, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: const LinearGradient(
                        colors: [AppColors.neonPurple, AppColors.neonCyan],
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: _goToHome,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool isPro = false;
  bool isTrialActive = true;
  int homeWatchedCount = 0;
  int flixWatchedCount = 0;

  InterstitialAd? _interstitialAd;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  final List<VideoItem> savedVideos = [];
  final List<String> searchHistory = [];

  @override
  void initState() {
    super.initState();
    _loadSavedPrefs();
    _loadInterstitialAd();
    _loadBannerAd();
  }

  Future<void> _loadSavedPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('search_history') ?? [];
    final savedRaw = prefs.getStringList('saved_videos') ?? [];
    if (!mounted) return;
    setState(() {
      searchHistory
        ..clear()
        ..addAll(history);
      savedVideos
        ..clear()
        ..addAll(savedRaw.map((s) => VideoItem.fromMap(jsonDecode(s))));
    });
  }

  Future<void> _persistSavedVideos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'saved_videos',
      savedVideos.map((v) => jsonEncode(v.toMap())).toList(),
    );
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdMobIds.homeInterstitialTestId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  void _loadBannerAd() {
    final banner = BannerAd(
      adUnitId: AdMobIds.bannerTestId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isBannerLoaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _isBannerLoaded = false);
        },
      ),
    );
    banner.load();
    _bannerAd = banner;
  }

  Future<void> _addSearchHistory(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    setState(() {
      searchHistory.remove(clean);
      searchHistory.insert(0, clean);
      if (searchHistory.length > 30) {
        searchHistory.removeLast();
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('search_history', searchHistory);
  }

  void _toggleSaveVideo(VideoItem video) {
    setState(() {
      final exists = savedVideos.any((v) => v.id == video.id);
      if (exists) {
        savedVideos.removeWhere((v) => v.id == video.id);
      } else {
        savedVideos.add(video);
      }
    });
    _persistSavedVideos();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          savedVideos.any((v) => v.id == video.id)
              ? 'Library में सेव किया गया'
              : 'Library से हटाया गया',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _openPlayer(VideoItem video, {bool isFlix = false}) {
    bool shouldShowAd = false;
    if (!isPro && !isTrialActive) {
      if (!isFlix) {
        homeWatchedCount++;
        if (homeWatchedCount % 8 == 0) shouldShowAd = true;
      } else {
        flixWatchedCount++;
        if (flixWatchedCount % 12 == 0) shouldShowAd = true;
      }
    }

    void navigateToPlayer() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(
            video: video,
            isSaved: savedVideos.any((v) => v.id == video.id),
            onToggleSave: () => _toggleSaveVideo(video),
          ),
        ),
      );
    }

    if (shouldShowAd && _interstitialAd != null) {
      final ad = _interstitialAd!;
      _interstitialAd = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadInterstitialAd();
          navigateToPlayer();
        },
        onAdFailedToShowFullScreenContent: (ad, _) {
          ad.dispose();
          _loadInterstitialAd();
          navigateToPlayer();
        },
      );
      ad.show();
    } else {
      if (shouldShowAd) _loadInterstitialAd();
      navigateToPlayer();
    }
  }

  Future<void> _openCreateOnYouTube() async {
    final uri = Uri.parse('https://www.youtube.com/upload');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        onOpenVideo: (v) => _openPlayer(v, isFlix: false),
        searchHistory: searchHistory,
        onSearchSubmitted: _addSearchHistory,
      ),
      FlixTab(
        onOpenVideo: (v) => _openPlayer(v, isFlix: true),
      ),
      const SizedBox.shrink(),
      LibraryTab(
        savedVideos: savedVideos,
        onOpenVideo: (v) => _openPlayer(v, isFlix: false),
      ),
      ProfileTab(
        isPro: isPro,
        isTrialActive: isTrialActive,
        onActivatePro: () => setState(() => isPro = true),
        onToggleTrial: () => setState(() => isTrialActive = !isTrialActive),
      ),
    ];

    final showBanner =
        !isPro && !isTrialActive && _isBannerLoaded && _bannerAd != null;

    return Scaffold(
      body: TwoToneBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(child: pages[_currentIndex]),
              if (showBanner)
                SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: AppColors.baseDark,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.neonCyan,
        unselectedItemColor: Colors.white54,
        onTap: (index) {
          if (index == 2) {
            _openCreateOnYouTube();
            return;
          }
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.smart_display_outlined), label: 'Flix'),
          BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline, size: 28), label: 'Create'),
          BottomNavigationBarItem(
              icon: Icon(Icons.video_library_outlined), label: 'Library'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
class HomeTab extends StatefulWidget {
  final ValueChanged<VideoItem> onOpenVideo;
  final List<String> searchHistory;
  final ValueChanged<String> onSearchSubmitted;

  const HomeTab({
    super.key,
    required this.onOpenVideo,
    required this.searchHistory,
    required this.onSearchSubmitted,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const String apiKey = 'YOUR_YOUTUBE_API_KEY';

  final List<String> categories = [
    'All',
    'Trending',
    'Songs',
    'Clips',
    'Explore',
    'Gaming',
    'Tech',
  ];

  final Map<String, String> categoryIds = const {
    'Songs': '10',
    'Gaming': '20',
    'Tech': '28',
  };

  String selectedCategory = 'All';
  bool loading = false;

  List<VideoItem> videos = const [
    VideoItem(
      id: 'aqz-KE-bpKQ',
      title: 'Big Buck Bunny 60fps 4K - Official Blender Short',
      channel: 'Blender Foundation',
      thumbnail: 'https://i.ytimg.com/vi/aqz-KE-bpKQ/hqdefault.jpg',
    ),
    VideoItem(
      id: 'LXb3EKWsInQ',
      title: 'COSTA RICA IN 4K 60fps HDR (Ultra HD)',
      channel: 'Jacob + Katie Schwarz',
      thumbnail: 'https://i.ytimg.com/vi/LXb3EKWsInQ/hqdefault.jpg',
    ),
    VideoItem(
      id: 'ysz5S6PUM-U',
      title: 'Flutter UI & App Architecture Showcase',
      channel: 'Flutter Official',
      thumbnail: 'https://i.ytimg.com/vi/ysz5S6PUM-U/hqdefault.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadCachedOrPopular('All');
  }

  Future<void> _loadCachedOrPopular(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'feed_cache_$category';
    final cachedRaw = prefs.getString(cacheKey);
    if (cachedRaw != null) {
      final List decoded = jsonDecode(cachedRaw);
      final cachedList = decoded.map((e) => VideoItem.fromMap(e)).toList();
      if (cachedList.isNotEmpty && mounted) {
        setState(() => videos = cachedList);
      }
    }

    if (apiKey == 'YOUR_YOUTUBE_API_KEY') return;

    setState(() => loading = true);
    try {
      final catParam = categoryIds[category] != null
          ? '&videoCategoryId=${categoryIds[category]}'
          : '';
      final url = Uri.parse(
        'https://www.googleapis.com/youtube/v3/videos?part=snippet&chart=mostPopular&regionCode=IN&maxResults=15$catParam&key=$apiKey',
      );
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final items = (data['items'] as List)
            .map((item) {
              final id = item['id']?.toString() ?? '';
              final snippet = item['snippet'] ?? {};
              return VideoItem(
                id: id,
                title: snippet['title'] ?? '',
                channel: snippet['channelTitle'] ?? '',
                thumbnail: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
              );
            })
            .where((v) => v.id.isNotEmpty)
            .toList();
        if (items.isNotEmpty && mounted) {
          setState(() => videos = items);
          await prefs.setString(
            cacheKey,
            jsonEncode(items.map((e) => e.toMap()).toList()),
          );
        }
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _searchVideos(String query) async {
    final clean = query.trim();
    if (clean.isEmpty || apiKey == 'YOUR_YOUTUBE_API_KEY') return;
    setState(() => loading = true);
    try {
      final url = Uri.parse(
        'https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&regionCode=IN&maxResults=12&q=${Uri.encodeComponent(clean)}&key=$apiKey',
      );
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final items = (data['items'] as List)
            .map((item) {
              final id = item['id']?['videoId']?.toString() ?? '';
              final snippet = item['snippet'] ?? {};
              return VideoItem(
                id: id,
                title: snippet['title'] ?? '',
                channel: snippet['channelTitle'] ?? '',
                thumbnail: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
              );
            })
            .where((v) => v.id.isNotEmpty)
            .toList();
        if (items.isNotEmpty && mounted) {
          setState(() => videos = items);
        }
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _openSearchDialog() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'YouTube पर खोजें...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: AppColors.neonCyan),
                  onPressed: () {
                    widget.onSearchSubmitted(ctrl.text);
                    _searchVideos(ctrl.text);
                    Navigator.pop(ctx);
                  },
                ),
              ),
              onSubmitted: (val) {
                widget.onSearchSubmitted(val);
                _searchVideos(val);
                Navigator.pop(ctx);
              },
            ),
            if (widget.searchHistory.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('हाल की खोज (अधिकतम 30):',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: widget.searchHistory.take(8).map((h) {
                  return ActionChip(
                    label: Text(h),
                    onPressed: () {
                      _searchVideos(h);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 6),
          child: Row(
            children: [
              const Text(
                'Klipzo',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _openSearchDialog,
                icon: const Icon(Icons.search, color: Colors.white, size: 28),
              ),
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('कोई नया नोटिफिकेशन नहीं है')),
                      );
                    },
                    icon: const Icon(Icons.notifications_none,
                        color: Colors.white, size: 28),
                  ),
                  Positioned(
                    right: 11,
                    top: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.neonPink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text('|', style: TextStyle(color: Colors.white24)),
            ),
            itemBuilder: (context, i) {
              final cat = categories[i];
              final active = cat == selectedCategory;
              return GestureDetector(
                onTap: () {
                  setState(() => selectedCategory = cat);
                  _loadCachedOrPopular(cat);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      cat,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        color: active ? Colors.white : Colors.white70,
                      ),
                    ),
                    if (active)
                      const Icon(Icons.arrow_drop_down,
                          color: AppColors.neonCyan, size: 16),
                  ],
                ),
              );
            },
          ),
        ),
        if (loading)
          const LinearProgressIndicator(
            color: AppColors.neonCyan,
            backgroundColor: Colors.transparent,
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final v = videos[index];
              return GestureDetector(
                onTap: () => widget.onOpenVideo(v),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.neonCyan.withOpacity(0.45),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15)),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                v.thumbnail,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.black45,
                                  child: const Icon(Icons.play_circle_outline,
                                      size: 48, color: AppColors.neonCyan),
                                ),
                              ),
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.neonCyan, width: 1.5),
                                  ),
                                  child: const Icon(Icons.play_arrow,
                                      color: Colors.white, size: 30),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.purpleGlow,
                              child: Icon(Icons.person,
                                  size: 18, color: Colors.white),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    v.channel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
  }
}
class VideoPlayerScreen extends StatefulWidget {
  final VideoItem video;
  final bool isSaved;
  final VoidCallback onToggleSave;

  const VideoPlayerScreen({
    super.key,
    required this.video,
    required this.isSaved,
    required this.onToggleSave,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late YoutubePlayerController _controller;
  bool liked = false;
  bool loopEnabled = false;
  bool touchLocked = false;
  double speed = 1.0;
  late bool saved;

  @override
  void initState() {
    super.initState();
    saved = widget.isSaved;
    _controller = YoutubePlayerController(
      initialVideoId: widget.video.id,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cycleSpeed() {
    const speeds = [1.0, 1.25, 1.5, 2.0];
    final next = speeds[(speeds.indexOf(speed) + 1) % speeds.length];
    setState(() => speed = next);
    _controller.setPlaybackRate(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TwoToneBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  YoutubePlayer(
                    controller: _controller,
                    showVideoProgressIndicator: true,
                    progressIndicatorColor: AppColors.neonCyan,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.video.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.video.channel,
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        _neonBtn(
                          icon: liked ? Icons.thumb_up : Icons.thumb_up_outlined,
                          label: 'Like',
                          color: AppColors.neonPink,
                          onTap: () => setState(() => liked = !liked),
                        ),
                        _neonBtn(
                          icon: Icons.comment_outlined,
                          label: 'Comment',
                          color: AppColors.neonCyan,
                          onTap: () {},
                        ),
                        _neonBtn(
                          icon: Icons.share_outlined,
                          label: 'Share',
                          color: AppColors.neonGreen,
                          onTap: () {},
                        ),
                        _neonBtn(
                          icon: Icons.speed,
                          label: '${speed}x',
                          color: AppColors.neonCyan,
                          onTap: _cycleSpeed,
                        ),
                        _neonBtn(
                          icon: Icons.hd_outlined,
                          label: '4K HD',
                          color: AppColors.neonPurple,
                          onTap: () {},
                        ),
                        _neonBtn(
                          icon: Icons.loop,
                          label: loopEnabled ? 'Loop On' : 'Loop',
                          color: AppColors.neonGreen,
                          onTap: () =>
                              setState(() => loopEnabled = !loopEnabled),
                        ),
                        _neonBtn(
                          icon: Icons.lock_outline,
                          label: 'Science Tech',
                          color: AppColors.neonCyan,
                          onTap: () => setState(() => touchLocked = true),
                        ),
                        _neonBtn(
                          icon: saved ? Icons.bookmark : Icons.bookmark_border,
                          label: 'Save',
                          color: AppColors.neonPurple,
                          onTap: () {
                            setState(() => saved = !saved);
                            widget.onToggleSave();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (touchLocked)
                Positioned.fill(
                  child: Container(
                    color: Colors.black54,
                    alignment: Alignment.center,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => touchLocked = false),
                      icon: const Icon(Icons.lock_open),
                      label: const Text('Science Tech Lock सक्रिय — अनलॉक करें'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _neonBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardDark.withOpacity(0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.75)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: color, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class FlixTab extends StatelessWidget {
  final ValueChanged<VideoItem> onOpenVideo;
  const FlixTab({super.key, required this.onOpenVideo});

  final List<VideoItem> shorts = const [
    VideoItem(
      id: 'aqz-KE-bpKQ',
      title: 'Neon City Night Drive #Shorts',
      channel: 'Klipzo Flix',
      thumbnail: 'https://i.ytimg.com/vi/aqz-KE-bpKQ/hqdefault.jpg',
    ),
    VideoItem(
      id: 'LXb3EKWsInQ',
      title: 'Nature 4K Vertical Clip #Shorts',
      channel: 'Nature Clips',
      thumbnail: 'https://i.ytimg.com/vi/LXb3EKWsInQ/hqdefault.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: shorts.length,
      itemBuilder: (context, i) {
        final s = shorts[i];
        return GestureDetector(
          onTap: () => onOpenVideo(s),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(s.thumbnail, fit: BoxFit.cover),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black45, Colors.transparent, Colors.black87],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Row(
                  children: const [
                    Text('Flix',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Spacer(),
                    Icon(Icons.search, color: Colors.white),
                    SizedBox(width: 14),
                    Icon(Icons.settings_outlined, color: Colors.white),
                  ],
                ),
              ),
              const Center(
                child: Icon(Icons.play_circle_fill,
                    size: 64, color: AppColors.neonCyan),
              ),
              Positioned(
                bottom: 24,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(s.channel,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LibraryTab extends StatelessWidget {
  final List<VideoItem> savedVideos;
  final ValueChanged<VideoItem> onOpenVideo;

  const LibraryTab({
    super.key,
    required this.savedVideos,
    required this.onOpenVideo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Library',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: savedVideos.isEmpty
                ? const Center(
                    child: Text(
                      'अभी कोई वीडियो सेव नहीं है।\nप्लेयर में Save बटन दबाकर यहाँ जोड़ें।',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60),
                    ),
                  )
                : ListView.builder(
                    itemCount: savedVideos.length,
                    itemBuilder: (_, i) {
                      final v = savedVideos[i];
                      return ListTile(
                        leading:
                            Image.network(v.thumbnail, width: 80, fit: BoxFit.cover),
                        title: Text(v.title, maxLines: 1),
                        subtitle: Text(v.channel),
                        onTap: () => onOpenVideo(v),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  final bool isPro;
  final bool isTrialActive;
  final VoidCallback onActivatePro;
  final VoidCallback onToggleTrial;

  const ProfileTab({
    super.key,
    required this.isPro,
    required this.isTrialActive,
    required this.onActivatePro,
    required this.onToggleTrial,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile & PRO',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.neonCyan),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPro
                      ? 'सक्रिय प्लान: Vid Klipzo PRO (विज्ञापन-मुक्त)'
                      : isTrialActive
                          ? 'सक्रिय प्लान: 3-दिन का फ़्री ट्रायल'
                          : 'सक्रिय प्लान: Free (विज्ञापन सहित)',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.neonCyan),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• बिना किसी विज्ञापन के सभी वीडियो और Flix देखें\n• ₹144/महीना PRO सब्सक्रिप्शन',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: onActivatePro,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonPurple,
                  ),
                  child: const Text('₹144/महीना PRO सक्रिय करें',
                      style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: onToggleTrial,
                  child: Text(
                    isTrialActive
                        ? 'डेमो: ट्रायल समाप्त करके विज्ञापन टेस्ट करें'
                        : 'डेमो: 3-दिन ट्रायल चालू करें',
                    style: const TextStyle(color: Colors.white60),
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
