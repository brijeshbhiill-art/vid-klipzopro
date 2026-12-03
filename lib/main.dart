import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'youtube_api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VidKlipzoApp());
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Klipzo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0D18),
        primaryColor: const Color(0xFF00E5FF),
      ),
      home: const MainAppShell(),
    );
  }
}

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _currentIndex = 0;
  bool _isProUser = false;
  String _userName = 'Klipzo User';
  String _userEmail = 'user@klipzo.app';
  final List<String> _savedVideos = [];
  final List<String> _likedVideos = [];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = prefs.getString('vid_klipzo_user_name') ?? 'Klipzo User';
      _userEmail = prefs.getString('vid_klipzo_user_email') ?? 'user@klipzo.app';
      _isProUser = prefs.getBool('vid_klipzo_is_pro') ?? false;
    });
  }

  Future<void> _updateProfile(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('vid_klipzo_user_name', name);
    await prefs.setString('vid_klipzo_user_email', email);
    if (!mounted) return;
    setState(() {
      _userName = name;
      _userEmail = email;
    });
  }

  Future<void> _togglePro(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vid_klipzo_is_pro', value);
    if (!mounted) return;
    setState(() => _isProUser = value);
  }

  void _toggleSaved(String title) {
    setState(() {
      if (_savedVideos.contains(title)) {
        _savedVideos.remove(title);
      } else {
        _savedVideos.insert(0, title);
      }
    });
  }

  void _toggleLiked(String title) {
    setState(() {
      if (_likedVideos.contains(title)) {
        _likedVideos.remove(title);
      } else {
        _likedVideos.insert(0, title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTabScreen(
        isProUser: _isProUser,
        savedVideos: _savedVideos,
        likedVideos: _likedVideos,
        onToggleSave: _toggleSaved,
        onToggleLike: _toggleLiked,
      ),
      ShortsTabScreen(
        onLike: _toggleLiked,
        onSave: _toggleSaved,
      ),
      LibraryTabScreen(
        savedVideos: _savedVideos,
        likedVideos: _likedVideos,
      ),
      ProfileTabScreen(
        name: _userName,
        email: _userEmail,
        isProUser: _isProUser,
        onSaveProfile: _updateProfile,
        onTogglePro: _togglePro,
      ),
    ];

    final navItems = [
      {'icon': Icons.home_rounded, 'label': 'Home', 'color': const Color(0xFF00E5FF)},
      {'icon': Icons.bolt_rounded, 'label': 'Shorts', 'color': const Color(0xFFFF2E93)},
      {'icon': Icons.video_library_rounded, 'label': 'Library', 'color': const Color(0xFFFFC107)},
      {'icon': Icons.person_rounded, 'label': 'Profile', 'color': const Color(0xFF00E676)},
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.4, -0.95),
            radius: 1.1,
            colors: [
              Color(0xFF4A1966),
              Color(0xFF141833),
              Color(0xFF0A0D18),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(child: tabs[_currentIndex]),
      ),
      bottomNavigationBar: Container(
        height: 62,
        decoration: const BoxDecoration(
          color: Color(0xFF091326),
          border: Border(top: BorderSide(color: Color(0xFF1E2D4A))),
        ),
        child: Row(
          children: List.generate(navItems.length, (i) {
            final active = _currentIndex == i;
            final color = navItems[i]['color'] as Color;
            return Expanded(
              child: InkWell(
                onTap: () => setState(() => _currentIndex = i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      navItems[i]['icon'] as IconData,
                      size: 22,
                      color: active ? color : Colors.white54,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      navItems[i]['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        color: active ? color : Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'youtube_api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VidKlipzoApp());
}

class VidKlipzoApp extends StatelessWidget {
  const VidKlipzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Klipzo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0D18),
        primaryColor: const Color(0xFF00E5FF),
      ),
      home: const MainAppShell(),
    );
  }
}

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _currentIndex = 0;
  bool _isProUser = false;
  String _userName = 'Klipzo User';
  String _userEmail = 'user@klipzo.app';
  final List<String> _savedVideos = [];
  final List<String> _likedVideos = [];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = prefs.getString('vid_klipzo_user_name') ?? 'Klipzo User';
      _userEmail = prefs.getString('vid_klipzo_user_email') ?? 'user@klipzo.app';
      _isProUser = prefs.getBool('vid_klipzo_is_pro') ?? false;
    });
  }

re<void> _updateProfile(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('vid_klipzo_user_name', name);
    await prefs.setString('vid_klipzo_user_email', email);
    if (!mounted) return;
    setState(() {
      _userName = name;
      _userEmail = email;
    });
  }

  Future<void> _togglePro(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vid_klipzo_is_pro', value);
    if (!mounted) return;
    setState(() => _isProUser = value);
  }

  void _toggleSaved(String title) {
    setState(() {
      if (_savedVideos.contains(title)) {
        _savedVideos.remove(title);
      } else {
        _savedVideos.insert(0, title);
      }
    });
  }

  void _toggleLiked(String title) {
    setState(() {
      if (_likedVideos.contains(title)) {
        _likedVideos.remove(title);
      } else {
        _likedVideos.insert(0, title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTabScreen(
        isProUser: _isProUser,
        savedVideos: _savedVideos,
        likedVideos: _likedVideos,
        onToggleSave: _toggleSaved,
        onToggleLike: _toggleLiked,
      ),
      ShortsTabScreen(
        onLike: _toggleLiked,
        onSave: _toggleSaved,
      ),
      LibraryTabScreen(
        savedVideos: _savedVideos,
        likedVideos: _likedVideos,
      ),
      ProfileTabScreen(
        name: _userName,
        email: _userEmail,
        isProUser: _isProUser,
        onSaveProfile: _updateProfile,
        onTogglePro: _togglePro,
      ),
    ];
final navItems = [
      {'icon': Icons.home_rounded, 'label': 'Home', 'color': const Color(0xFF00E5FF)},
      {'icon': Icons.bolt_rounded, 'label': 'Shorts', 'color': const Color(0xFFFF2E93)},
      {'icon': Icons.video_library_rounded, 'label': 'Library', 'color': const Color(0xFFFFC107)},
      {'icon': Icons.person_rounded, 'label': 'Profile', 'color': const Color(0xFF00E676)},
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.4, -0.95),
            radius: 1.1,
            colors: [
              Color(0xFF4A1966),
              Color(0xFF141833),
              Color(0xFF0A0D18),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(child: tabs[_currentIndex]),
      ),
      bottomNavigationBar: Container(
        height: 62,
        decoration: const BoxDecoration(
          color: Color(0xFF091326),
          border: Border(top: BorderSide(color: Color(0xFF1E2D4A))),
        ),
        child: Row(
          children: List.generate(navItems.length, (i) {
            final active = _currentIndex == i;
            final color = navItems[i]['color'] as Color;
            return Expanded(
              child: InkWell(
                onTap: () => setState(() => _currentIndex = i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      navItems[i]['icon'] as IconData,
                      size: 22,
                      color: active ? color : Colors.white54,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      navItems[i]['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        color: active ? color : Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
} 
class HomeTabScreen extends StatefulWidget {
  final bool isProUser;
  final List<String> savedVideos;
  final List<String> likedVideos;
  final void Function(String title) onToggleSave;
  final void Function(String title) onToggleLike;

  const HomeTabScreen({
    super.key,
    required this.isProUser,
    required this.savedVideos,
    required this.likedVideos,
    required this.onToggleSave,
    required this.onToggleLike,
  });

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final List<String> _categories = ['All', 'Trending', 'Songs', 'Clips', 'Explore'];
  int _selectedCat = 0;
  String _query = '';
  String _activeTitle = 'Amazing Sci-Fi Cinematic Trailer 4K';
  String _activeEmbedUrl = 'https://www.youtube.com/embed/dQw4w9WgXcQ';
  double _speed = 1.0;
  bool _loop = false;
  bool _isLoadingApi = false;
  List<YouTubeVideoItem> _apiItems = [];

  late final WebViewController _playerController;

  final List> _videos = [
    {
      'title': 'Amazing Sci-Fi Cinematic Trailer 4K',
      'meta': '12M views • 3 days ago',
      'cat': 'Trending',
      'url': 'https://www.youtube.com/embed/dQw4w9WgXcQ',
    },
    {
      'title': 'Mind Relax Lofi • Slowed + Reverb',
      'meta': '1.7L views • 5 days ago',
      'cat': 'Songs',
      'url': 'https://www.youtube.com/embed/jNQXAC9IVRw',
    },
    {
      'title': 'Space & Universe Science Full HD',
      'meta': '850K views • 1 week ago',
      'cat': 'Explore',
      'url': 'https://www.youtube.com/embed/aqz-KE-bpKQ',
    },
    {
      'title': 'Gaming Highlights & Pro Clips',
      'meta': '930K views • 4 days ago',
      'cat': 'Clips',
      'url': 'https://www.youtube.com/embed/aqz-KE-bpKQ',
    },
    {
      'title': 'Romantic Hindi Acoustic Session',
      'meta': '420K views • 2 days ago',
      'cat': 'Songs',
      'url': 'https://www.youtube.com/embed/jNQXAC9IVRw',
    },
    {
      'title': 'Future Tech Lab Breakdown',
      'meta': '610K views • 6 days ago',
      'cat': 'Explore',
      'url': 'https://www.youtube.com/embed/dQw4w9WgXcQ',
    },
  ];

  @override
  void initState() {
    super.initState();
    _playerController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(_activeEmbedUrl));
    _loadTrending();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTrending() async {
    if (YouTubeApiService.apiKey == 'YOUR_YOUTUBE_DATA_API_V3_KEY') return;
    setState(() => _isLoadingApi = true);
    try {
      final list = await YouTubeApiService.fetchTrendingIndia();
      if (!mounted) return;
      setState(() {
        _apiItems = list;
        if (list.isNotEmpty) {
          _activeTitle = list.first.title;
          _activeEmbedUrl = list.first.embedUrl;
        }
      });
      if (list.isNotEmpty) {
        _playerController.loadRequest(Uri.parse(_activeEmbedUrl));
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingApi = false);
    }
  }

  Future<void> _searchYouTube(String text) async {
    final q = text.trim();
    if (q.isEmpty || YouTubeApiService.apiKey == 'YOUR_YOUTUBE_DATA_API_V3_KEY') {
      return;
    }
    setState(() => _isLoadingApi = true);
    try {
      final list = await YouTubeApiService.searchVideos(query: q);
      if (!mounted) return;
      setState(() {
        _apiItems = list;
        if (list.isNotEmpty) {
          _activeTitle = list.first.title;
          _activeEmbedUrl = list.first.embedUrl;
        }
      });
      if (list.isNotEmpty) {
        _playerController.loadRequest(Uri.parse(_activeEmbedUrl));
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingApi = false);
    }
  }

  void _playVideo(String title, String url) {
    setState(() {
      _activeTitle = title;
      _activeEmbedUrl = url;
    });
    _playerController.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    final catName = _categories[_selectedCat];
    final q = _query.trim().toLowerCase();

    final List> sourceList = _apiItems.isNotEmpty
        ? _apiItems
            .map((v) => {
                  'title': v.title,
                  'meta': v.channelTitle,
                  'cat': 'Trending',
                  'url': v.embedUrl,
                })
            .toList()
        : _videos;

    final filtered = sourceList.where((v) {
      final okCat = _apiItems.isNotEmpty || catName == 'All' || v['cat'] == catName;
      final okQ = q.isEmpty || (v['title'] ?? '').toLowerCase().contains(q);
      return okCat && okQ;
    }).toList();

    final isLiked = widget.likedVideos.contains(_activeTitle);
    final isSaved = widget.savedVideos.contains(_activeTitle);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
      children: [
        Row(
          children: [
            const Text(
              'Klipzo',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF141A2E).withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(fontSize: 13, color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Search videos...',
                          hintStyle: TextStyle(color: Colors.white54, fontSize: 12.5),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                        onSubmitted: _searchYouTube,
                      ),
                    ),
                    const Icon(Icons.search_rounded, size: 19, color: Colors.white70),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_categories.length, (i) {
              final active = _selectedCat == i;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_categories[i]),
                  selected: active,
                  selectedColor: Colors.white,
                  backgroundColor: const Color(0xFF141A2E),
                  labelStyle: TextStyle(
                    color: active ? Colors.black : Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedCat = i),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: WebViewWidget(controller: _playerController),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _activeTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => widget.onToggleLike(_activeTitle),
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: const Color(0xFFFF2E93),
                ),
                label: Text(isLiked ? 'Liked' : 'Like'),
              ),
              TextButton.icon(
                onPressed: () => widget.onToggleSave(_activeTitle),
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  size: 18,
                  color: const Color(0xFFFFC107),
                ),
                label: Text(isSaved ? 'Saved' : 'Save'),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _speed = _speed >= 2.0 ? 1.0 : _speed + 0.25;
                  });
                  _playerController.runJavaScript(
                    'document.querySelectorAll("video").forEach(v => v.playbackRate = $_speed);',
                  );
                },
                icon: const Icon(Icons.speed, size: 18, color: Color(0xFF00E5FF)),
                label: Text('${_speed}x'),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _loop = !_loop),
                icon: Icon(
                  Icons.repeat,
                  size: 18,
                  color: _loop ? const Color(0xFF00E676) : Colors.white70,
                ),
                label: Text(_loop ? 'Loop On' : 'Loop'),
              ),
            ],
          ),
        ),
        if (_isLoadingApi)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: CircularProgressIndicator()),
          ),
        const SizedBox(height: 8),
        ...List.generate(filtered.length, (index) {
          final item = filtered[index];
          final videoNumber = index + 1;
          final showAdAfter = !widget.isProUser && videoNumber % 5 == 0;

          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                tileColor: const Color(0xFF10172A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                leading: const SizedBox(
                  width: 80,
                  height: 45,
                  child: ColoredBox(
                    color: Color(0xFF1C2846),
                    child: Icon(Icons.play_arrow_rounded, color: Color(0xFF00E5FF)),
                  ),
                ),
                title: Text(
                  item['title'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  item['meta'] ?? '',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white54),
                ),
                onTap: () => _playVideo(item['title'] ?? '', item['url'] ?? ''),
              ),
              const SizedBox(height: 8),
              if (showAdAfter)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF162038),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFC107).withOpacity(0.5)),
                  ),
                  child: const Text(
                    'AD • Sponsored Card (Every 5th Video)',
                    style: TextStyle(fontSize: 12, color: Color(0xFFFFC107)),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}
class ShortsTabScreen extends StatelessWidget {
  final void Function(String title) onLike;
  final void Function(String title) onSave;

  const ShortsTabScreen({
    super.key,
    required this.onLike,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final items = ['Short #1', 'Short #2', 'Short #3'];
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: items.length,
      itemBuilder: (context, idx) {
        final label = items[idx];
        return Center(
          child: AspectRatio(
            aspectRatio: 9 / 16,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF121A2E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => onLike(label),
                        icon: const Icon(Icons.favorite_border, color: Color(0xFFFF2E93)),
                      ),
                      IconButton(
                        onPressed: () => onSave(label),
                        icon: const Icon(Icons.bookmark_border, color: Color(0xFFFFC107)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class LibraryTabScreen extends StatelessWidget {
  final List<String> savedVideos;
  final List<String> likedVideos;

  const LibraryTabScreen({
    super.key,
    required this.savedVideos,
    required this.likedVideos,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Library', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.bookmark_border, color: Color(0xFFFFC107)),
          title: const Text('Saved Videos'),
          subtitle: Text('${savedVideos.length} saved'),
        ),
        ListTile(
          leading: const Icon(Icons.favorite_border, color: Color(0xFFFF2E93)),
          title: const Text('Liked Videos'),
          subtitle: Text('${likedVideos.length} liked'),
        ),
      ],
    );
  }
}

class ProfileTabScreen extends StatelessWidget {
  final String name;
  final String email;
  final bool isProUser;
  final Future<void> Function(String name, String email) onSaveProfile;
  final Future<void> Function(bool value) onTogglePro;

  const ProfileTabScreen({
    super.key,
    required this.name,
    required this.email,
    required this.isProUser,
    required this.onSaveProfile,
    required this.onTogglePro,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(name),
          subtitle: Text(email),
          trailing: IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              final nameCtrl = TextEditingController(text: name);
              final emailCtrl = TextEditingController(text: email);
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF141C32),
                  title: const Text('Edit Profile'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: nameCtrl),
                      TextField(controller: emailCtrl),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () async {
                        await onSaveProfile(
                          nameCtrl.text.trim().isEmpty ? name : nameCtrl.text.trim(),
                          emailCtrl.text.trim().isEmpty ? email : emailCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('PRO Mode (No Feed Ads)'),
          value: isProUser,
          onChanged: onTogglePro,
        ),
      ],
    );
  }
}
