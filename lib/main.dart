import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

const String youtubeApiKey = 'YOUR_YOUTUBE_API_KEY';
const String unityGameId = 'YOUR_UNITY_GAME_ID';
const String unityBannerPlacementId = 'Banner_Android';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UnityAds.init(
    gameId: unityGameId,
    testMode: true,
    onComplete: () => debugPrint('Unity Ads Ready'),
    onFailed: (error, message) => debugPrint('Unity Ads Error: $error $message'),
  );
  runApp(const VidKlipzoApp());
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vid Klipzo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD32F2F),
          secondary: Color(0xFFD32F2F),
        ),
      ),
      home: const AuthGateScreen(),
    );
  }
}

class VideoItem {
  final String id;
  final String title;
  final String channel;
  final String thumbnailUrl;
  final String meta;
  final String duration;

  VideoItem({
    required this.id,
    required this.title,
    required this.channel,
    required this.thumbnailUrl,
    required this.meta,
    required this.duration,
  });
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _checking = true;
  bool _signedUp = false;

  @override
  void initState() {
    super.initState();
    _loadAuth();
  }

  Future<void> _loadAuth() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _signedUp = prefs.getBool('vid_klipzo_signed_up') ?? false;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F))),
      );
    }
    if (_signedUp) {
      return const KlipzoHomePage();
    }
    return SignUpScreen(
      onDone: () => setState(() => _signedUp = true),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SignUpScreen({super.key, required this.onDone});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vid_klipzo_signed_up', true);
    await prefs.setString('vid_klipzo_user_name', _nameCtrl.text.trim());
    await prefs.setString('vid_klipzo_user_email', _emailCtrl.text.trim());
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const Text(
                  'Klipzo',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                const SizedBox(height: 8),
                const Text(
                  'शुरू करने के लिए साइन-अप करें',
                  style: TextStyle(fontSize: 15, color: Colors.white60),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(hintText: 'पूरा नाम'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'नाम लिखें' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(hintText: 'ईमेल पता'),
                  validator: (v) => (v == null || !v.contains('@')) ? 'सही ईमेल लिखें' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(hintText: 'पासवर्ड'),
                  validator: (v) => (v == null || v.length < 6) ? 'कम से कम 6 अक्षर' : null,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
                    onPressed: _saving ? null : _submit,
                    child: const Text('Sign Up', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('vid_klipzo_signed_up', true);
                            if (!mounted) return;
                            widget.onDone();
                          },
                    child: const Text('Skip', style: TextStyle(color: Colors.white60)),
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
￼Enterimport 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

const String youtubeApiKey = 'YOUR_YOUTUBE_API_KEY';
const String unityGameId = 'YOUR_UNITY_GAME_ID';
const String unityBannerPlacementId = 'Banner_Android';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UnityAds.init(
    gameId: unityGameId,
    testMode: true,
    onComplete: () => debugPrint('Unity Ads Ready'),
    onFailed: (error, message) => debugPrint('Unity Ads Error: $error $message'),
  );
  runApp(const VidKlipzoApp());
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vid Klipzo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD32F2F),
          secondary: Color(0xFFD32F2F),
        ),
      ),
      home: const AuthGateScreen(),
    );
  }
}

class VideoItem {
  final String id;
  final String title;
  final String channel;
  final String thumbnailUrl;
  final String meta;
  final String duration;

  VideoItem({
    required this.id,
    required this.title,
    required this.channel,
    required this.thumbnailUrl,
    required this.meta,
    required this.duration,
  });
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _checking = true;
  bool _signedUp = false;

rride
  void initState() {
    super.initState();
    _loadAuth();
  }

  Future<void> _loadAuth() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _signedUp = prefs.getBool('vid_klipzo_signed_up') ?? false;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F))),
      );
    }
    if (_signedUp) {
      return const KlipzoHomePage();
    }
    return SignUpScreen(
      onDone: () => setState(() => _signedUp = true),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SignUpScreen({super.key, required this.onDone});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vid_klipzo_signed_up', true);
    await prefs.setString('vid_klipzo_user_name', _nameCtrl.text.trim());
    await prefs.setString('vid_klipzo_user_email', _emailCtrl.text.trim());
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
class KlipzoHomePage extends StatefulWidget {
  const KlipzoHomePage({super.key});

  @override
  State<KlipzoHomePage> createState() => _KlipzoHomePageState();
}

class _KlipzoHomePageState extends State<KlipzoHomePage> {
  final List<String> _categories = ['All', 'Trending', 'Songs', 'Clips', 'Explore'];
  final Map<String, String?> _categoryIds = {
    'All': null,
    'Trending': null,
    'Songs': '10',
    'Clips': '23',
    'Explore': '24',
  };
  final Map<String, List<VideoItem>> _cache = {};
  final TextEditingController _searchCtrl = TextEditingController();

  int _selectedCategory = 0;
  int _selectedNav = 0;
  bool _loading = true;
  String? _error;
  List<VideoItem> _videos = [];

  @override
  void initState() {
    super.initState();
    _fetchCategory(_categories[_selectedCategory]);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchCategory(String category, {bool refresh = false}) async {
    final key = 'cat_$category';
    if (!refresh && _cache.containsKey(key)) {
      setState(() {
        _videos = _cache[key]!;
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final params = <String, String>{
        'part': 'snippet,contentDetails,statistics',
        'chart': 'mostPopular',
        'regionCode': 'IN',
        'maxResults': '25',
        'key': youtubeApiKey,
      };
      final catId = _categoryIds[category];
      if (catId != null) params['videoCategoryId'] = catId;

      final res = await http.get(Uri.https('www.googleapis.com', '/youtube/v3/videos', params));
      if (res.statusCode == 200) {
        final jsonMap = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (jsonMap['items'] as List<dynamic>? ?? [])
            .map((e) => _toVideoItem(e as Map<String, dynamic>))
            .toList();
        _cache[key] = list;
        setState(() {
          _videos = list;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'API Error (${res.statusCode})';
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _error = 'नेटवर्क समस्या';
        _loading = false;
      });
    }
  }

  Future<void> _runSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      _fetchCategory(_categories[_selectedCategory]);
      return;
    }
    final key = 'q_${q.toLowerCase()}';
    if (_cache.containsKey(key)) {
      setState(() {
        _videos = _cache[key]!;
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final searchRes = await http.get(
        Uri.https('www.googleapis.com', '/youtube/v3/search', {
          'part': 'snippet',
          'q': q,
          'type': 'video',
          'regionCode': 'IN',
          'maxResults': '20',
          'key': youtubeApiKey,
        }),
      );
      if (searchRes.statusCode != 200) {
        setState(() {
          _error = 'सर्च विफल (${searchRes.statusCode})';
          _loading = false;
        });
        return;
      }
      final searchJson = jsonDecode(searchRes.body) as Map<String, dynamic>;
      final ids = (searchJson['items'] as List<dynamic>? ?? [])
          .map((e) => e['id']?['videoId'] as String?)
          .whereType<String>()
          .toList();
      if (ids.isEmpty) {
        setState(() {
          _videos = [];
          _loading = false;
        });
        return;
      }

      final detailsRes = await http.get(
        Uri.https('www.googleapis.com', '/youtube/v3/videos', {
          'part': 'snippet,contentDetails,statistics',
          'id': ids.join(','),
          'key': youtubeApiKey,
        }),
      );
      if (detailsRes.statusCode == 200) {
        final detailsJson = jsonDecode(detailsRes.body) as Map<String, dynamic>;
        final list = (detailsJson['items'] as List<dynamic>? ?? [])
            .map((e) => _toVideoItem(e as Map<String, dynamic>))
            .toList();
        _cache[key] = list;
        setState(() {
          _videos = list;
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _error = 'सर्च त्रुटि';
        _loading = false;
      });
    }
  }

  VideoItem _toVideoItem(Map<String, dynamic> item) {
    final sn = item['snippet'] as Map<String, dynamic>? ?? {};
    final cd = item['contentDetails'] as Map<String, dynamic>? ?? {};
    final st = item['statistics'] as Map<String, dynamic>? ?? {};
    final th = sn['thumbnails'] as Map<String, dynamic>? ?? {};
    final thumb = (th['high']?['url'] ?? th['medium']?['url'] ?? '') as String;
    final views = int.tryParse(st['viewCount']?.toString() ?? '0') ?? 0;
    final dt = DateTime.tryParse(sn['publishedAt']?.toString() ?? '');
    return VideoItem(
      id: item['id']?.toString() ?? '',
      title: sn['title']?.toString() ?? 'Video',
      channel: sn['channelTitle']?.toString() ?? 'Channel',
      thumbnailUrl: thumb,
      meta: '${_fmtViews(views)} · ${_fmtAgo(dt)}',
      duration: _fmtDur(cd['duration']?.toString() ?? 'PT0S'),
    );
  }

  String _fmtViews(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M views';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K views';
    return '$v views';
  }

  String _fmtAgo(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inDays >= 365) return '${diff.inDays ~/ 365}y ago';
    if (diff.inDays >= 30) return '${diff.inDays ~/ 30}mo ago';
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    return 'Just now';
  }

  String _fmtDur(String iso) {
    final m = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?').firstMatch(iso);
    if (m == null) return '00:00';
    final h = int.tryParse(m.group(1) ?? '0') ?? 0;
    final min = (int.tryParse(m.group(2) ?? '0') ?? 0).toString().padLeft(2, '0');
    final sec = (int.tryParse(m.group(3) ?? '0') ?? 0).toString().padLeft(2, '0');
    return h > 0 ? '$h:$min:$sec' : '$min:$sec';
  }

  bool _isAdRow(int index) {
    if (index == 5) return true;
    if (index > 5 && (index - 5) % 12 == 0) return true;
    return false;
  }

  Widget _homeFeedBody() {
    final total = _videos.isEmpty
        ? 0
        : _videos.length + (_videos.length >= 5 ? 1 + ((_videos.length - 5) ~/ 12) : 0);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Row(
            children: [
              const Text(
                'Klipzo',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A20),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _runSearch,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search videos',
                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 15),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search, color: Colors.white54, size: 22),
                        onPressed: () => _runSearch(_searchCtrl.text),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final active = _selectedCategory == index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = index);
                    _searchCtrl.clear();
                    _fetchCategory(_categories[index]);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF2C2C35) : const Color(0xFF16161C),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: active ? Colors.white24 : Colors.white10),
                    ),
                    child: Text(
                      _categories[index],
                      style: TextStyle(
                        color: active ? Colors.white : Colors.white60,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Container(height: 2.5, width: double.infinity, color: const Color(0xFFB71C1C)),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)))
              : _error != null
                  ? Center(
                      child: ElevatedButton(
                        onPressed: () => _fetchCategory(_categories[_selectedCategory], refresh: true),
                        child: Text('$_error • Retry'),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _fetchCategory(_categories[_selectedCategory], refresh: true),
                      child: ListView.builder(
                        itemCount: total,
                        itemBuilder: (context, index) {
                          if (_isAdRow(index)) {
                            return const KlipzoUnityBannerCard();
                          }
                          final adsBefore = index > 5 ? 1 + ((index - 5) ~/ 13) : 0;
                          final dataIndex = index - adsBefore;
                          if (dataIndex >= _videos.length) return const SizedBox.shrink();
                          final item = _videos[dataIndex];

                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => VideoPlayerScreen(video: item)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(item.thumbnailUrl, fit: BoxFit.cover),
                                        Positioned(
                                          right: 10,
                                          bottom: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            color: Colors.black87,
                                            child: Text(
                                              item.duration,
                                              style: const TextStyle(color: Colors.white, fontSize: 12),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(12, 10, 6, 4),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const CircleAvatar(
                                          radius: 18,
                                          backgroundColor: Color(0xFF252530),
                                          child: Icon(Icons.person_outline, color: Colors.white70, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                '${item.channel} • ${item.meta}',
                                                style: const TextStyle(color: Colors.white54, fontSize: 13),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.more_vert, color: Colors.white60, size: 20),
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
        ),
      ],
    );
  }

  Widget _currentBody() {
    switch (_selectedNav) {
      case 1:
        return const ShortsTabScreen();
      case 2:
        return const LibraryTabScreen();
      case 3:
        return const ProfileTabScreen();
      case 0:
      default:
        return _homeFeedBody();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _currentBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedNav,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0A0A0D),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        onTap: (idx) => setState(() => _selectedNav = idx),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.movie_filter_outlined), label: 'Short'),
          BottomNavigationBarItem(icon: Icon(Icons.view_carousel_outlined), label: 'Library'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
class VideoPlayerScreen extends StatefulWidget {
  final VideoItem video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool _liked = false;
  bool _saved = false;
  bool _loop = false;
  bool _hd4k = true;
  bool _locked = false;
  double _speed = 1.0;
  final List<double> _speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
  final List<String> _comments = ['बेहतरीन वीडियो!', '4K क्वालिटी अच्छी है।'];
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 1)),
    );
  }

  void _openComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14141A),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ..._comments.map((c) => ListTile(dense: true, title: Text(c))),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      decoration: const InputDecoration(hintText: 'कमेंट लिखें...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFFD32F2F)),
                    onPressed: () {
                      final t = _commentCtrl.text.trim();
                      if (t.isEmpty) return;
                      setState(() => _comments.insert(0, t));
                      setSheet(() {});
                      _commentCtrl.clear();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(widget.video.thumbnailUrl, fit: BoxFit.cover),
                      Container(color: Colors.black38),
                      Positioned(
                        top: 6,
                        left: 6,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const Center(
                        child: Icon(Icons.play_circle_fill, color: Colors.white, size: 60),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                  child: Text(
                    widget.video.title,
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '${widget.video.channel} • ${widget.video.meta}',
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      _Btn(
                        icon: Icons.thumb_up_outlined,
                        label: 'Like',
                        active: _liked,
                        onTap: () {
                          setState(() => _liked = !_liked);
                          _msg(_liked ? 'Liked' : 'Unliked');
                        },
                      ),
                      const SizedBox(width: 8),
                      _Btn(icon: Icons.comment_outlined, label: 'Comment', active: false, onTap: _openComments),
                      const SizedBox(width: 8),
                      _Btn(
                        icon: Icons.share_outlined,
                        label: 'Share',
                        active: false,
                        onTap: () => _msg('Share: ${widget.video.title}'),
                      ),
                      const SizedBox(width: 8),
                      _Btn(
                        icon: Icons.speed,
                        label: 'Speed (${_speed}x)',
                        active: _speed != 1.0,
                        onTap: () {
                          final next = (_speeds.indexOf(_speed) + 1) % _speeds.length;
                          setState(() => _speed = _speeds[next]);
                          _msg('Speed: ${_speed}x');
                        },
                      ),
                      const SizedBox(width: 8),
                      _Btn(
                        icon: Icons.high_quality,
                        label: '4K HD',
                        active: _hd4k,
                        onTap: () {
                          setState(() => _hd4k = !_hd4k);
                          _msg(_hd4k ? '4K HD On' : '4K HD Off');
                        },
                      ),
                      const SizedBox(width: 8),
                      _Btn(
                        icon: Icons.repeat,
                        label: 'Loop',
                        active: _loop,
                        onTap: () {
                          setState(() => _loop = !_loop);
                          _msg(_loop ? 'Loop On' : 'Loop Off');
                        },
                      ),
                      const SizedBox(width: 8),
                      _Btn(
                        icon: Icons.lock_outline,
                        label: 'Touch Lock',
                        active: _locked,
                        onTap: () => setState(() => _locked = true),
                      ),
                      const SizedBox(width: 8),
                      _Btn(
                        icon: Icons.bookmark_border,
                        label: 'Save',
                        active: _saved,
                        onTap: () {
                          setState(() => _saved = !_saved);
                          _msg(_saved ? 'Saved' : 'Unsaved');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_locked)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.72),
                  alignment: Alignment.center,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
                    onPressed: () => setState(() => _locked = false),
                    icon: const Icon(Icons.lock_open, color: Colors.white),
                    label: const Text('Unlock', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Btn({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF28181B) : const Color(0xFF16161C),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? const Color(0xFFD32F2F) : Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: active ? const Color(0xFFEF5350) : Colors.white),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class KlipzoUnityBannerCard extends StatelessWidget {
  const KlipzoUnityBannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF17171E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: UnityBannerAd(placementId: unityBannerPlacementId),
      ),
    );
  }
}

class ShortsTabScreen extends StatelessWidget {
  const ShortsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: 3,
      itemBuilder: (_, idx) => Center(
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: Container(
            color: const Color(0xFF16161C),
            alignment: Alignment.center,
            child: Text('Short #${idx + 1}', style: const TextStyle(color: Colors.white, fontSize: 18)),
          ),
        ),
      ),
    );
  }
}

class LibraryTabScreen extends StatelessWidget {
  const LibraryTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text('Library', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
        SizedBox(height: 12),
        ListTile(leading: Icon(Icons.history), title: Text('Watch History')),
        ListTile(leading: Icon(Icons.bookmark_border), title: Text('Saved Videos')),
      ],
    );
  }
}

class ProfileTabScreen extends StatefulWidget {
  const ProfileTabScreen({super.key});

  @override
  State<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends State<ProfileTabScreen> {
  String _name = 'Klipzo User';
  String _email = 'user@klipzo.app';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString('vid_klipzo_user_name') ?? 'Klipzo User';
      _email = prefs.getString('vid_klipzo_user_email') ?? 'user@klipzo.app';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(_name),
          subtitle: Text(_email),
        ),
      ],
    );
  }
}
