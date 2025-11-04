import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/reels_analytics.dart';
import '../models/influencer_data.dart';
import '../services/recent_searches_service.dart';
import 'reels_detail_screen.dart';
import 'login_screen.dart';
import 'create_post_screen.dart';
import 'notifications_screen.dart';
import 'discover_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final RecentSearchesService _recentSearchesService = RecentSearchesService();
  List<ReelsAnalytics> _displayedReels = [];
  bool _isSearching = false;
  String _searchQuery = '';
  bool _isLoadingDefaultCreators = false;

  // Дефолтные креаторы для загрузки
  static const List<String> _defaultUsernames = [
    'cristiano',
    'leomessi',
    'arianagrande',
    'kyliejenner',
    'selenagomez',
  ];

  @override
  void initState() {
    super.initState();
    _displayedReels = MockData.getMockReels();
    _searchController.addListener(_onSearchChanged);
    // Слушаем изменения в последних поисках
    _recentSearchesService.addListener(_onRecentSearchesChanged);
    // Загружаем дефолтных креаторов, если список пуст
    _loadDefaultCreators();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _recentSearchesService.removeListener(_onRecentSearchesChanged);
    super.dispose();
  }

  void _onRecentSearchesChanged() {
    setState(() {
      // Обновляем UI при изменении последних поисков
    });
  }

  // Загрузка дефолтных креаторов
  Future<void> _loadDefaultCreators() async {
    // Если уже есть креаторы, не загружаем дефолтных
    if (_recentSearchesService.recentCreators.isNotEmpty) {
      return;
    }

    setState(() {
      _isLoadingDefaultCreators = true;
    });

    // Загружаем всех креаторов параллельно
    final futures = _defaultUsernames.map((username) => _loadCreator(username));
    await Future.wait(futures, eagerError: false);

    if (mounted) {
      setState(() {
        _isLoadingDefaultCreators = false;
      });
    }
  }

  // Загрузка одного креатора
  Future<void> _loadCreator(String username) async {
    try {
      final String apiUrl;
      if (kIsWeb) {
        final encodedUrl = Uri.encodeComponent(
            'https://api.rekreate.ai/getInfluencerDB/$username');
        apiUrl = 'https://api.allorigins.win/get?url=$encodedUrl';
      } else {
        apiUrl = 'https://api.rekreate.ai/getInfluencerDB/$username';
      }

      final url = Uri.parse(apiUrl);
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          return http.Response('', 408); // Timeout
        },
      );

      if (response.statusCode == 200) {
        dynamic jsonData;
        if (kIsWeb) {
          final proxyResponse = json.decode(response.body);
          if (proxyResponse['contents'] != null) {
            jsonData = json.decode(proxyResponse['contents']);
          } else {
            return;
          }
        } else {
          jsonData = json.decode(response.body);
        }

        final influencerData = InfluencerData.fromJson(jsonData);
        _recentSearchesService.addCreator(influencerData.influencer);
      }
    } catch (e) {
      // Игнорируем ошибки при загрузке дефолтных креаторов
      // Просто не добавляем их в список
    }
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _isSearching = _searchQuery.isNotEmpty;
      
      if (_isSearching) {
        _displayedReels = _getTopReelsBySearch(_searchQuery);
      } else {
        _displayedReels = MockData.getMockReels();
      }
    });
  }

  List<ReelsAnalytics> _getTopReelsBySearch(String query) {
    final allTopReels = MockData.getTopViralReels();
    
    if (query.trim().isEmpty) {
      return allTopReels;
    }
    
    final queryLower = query.toLowerCase();
    final filtered = allTopReels.where((reel) {
      return reel.title.toLowerCase().contains(queryLower) ||
          reel.emotionalTriggers.any((trigger) => 
            trigger.type.toLowerCase().contains(queryLower));
    }).toList();
    
    return filtered.isNotEmpty ? filtered : allTopReels;
  }

  @override
  Widget build(BuildContext context) {
    if (_isSearching) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1B2E),
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: const Color(0xFF1A1B2E),
              foregroundColor: Colors.white,
              title: const Text(
                'Home',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              actions: [
                IconButton(
                  icon: Stack(
                    children: [
                      const Icon(Icons.notifications),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 8,
                            minHeight: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _buildSearchBar(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Топовые Reels по запросу "${_searchQuery}"',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_displayedReels.isEmpty && _isSearching)
                    _buildEmptySearchState()
                  else
                    ..._displayedReels.map((reel) => _buildReelCard(context, reel)),
                ]),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1B2E),
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            backgroundColor: const Color(0xFF1A1B2E),
            foregroundColor: Colors.white,
            pinned: true,
            elevation: 0,
            title: const Text(
              'Home',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.purple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreatePostScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          // Поиск
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: _buildSearchBar(),
            ),
          ),
          // Профили пользователей
          SliverToBoxAdapter(
            child: _buildUsersSection(),
          ),
          // Контент карточки
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildContentCard(
                  category: 'Trending',
                  title: 'Mastering the Art of Storytelling',
                  description: 'Learn how to captivate your audience with compelling narratives.',
                  imageColor: Colors.green,
                  icon: Icons.auto_stories,
                ),
                const SizedBox(height: 16),
                _buildContentCard(
                  category: 'Featured',
                  title: 'The Power of Visuals',
                  description: 'Explore the impact of visual elements in content creation.',
                  imageColor: Colors.blue,
                  icon: Icons.visibility,
                ),
                const SizedBox(height: 16),
                _buildContentCard(
                  category: 'Tips & Tricks',
                  title: 'Optimizing Your Content for Virality',
                  description: 'Discover strategies to increase the reach and engagement of your content.',
                  imageColor: Colors.amber,
                  icon: Icons.lightbulb,
                ),
                const SizedBox(height: 32),
                // Ваши Reels
                const Text(
                  'Ваши Reels',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                ..._displayedReels.map((reel) => _buildReelCard(context, reel)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersSection() {
    final recentCreators = _recentSearchesService.recentCreators;
    
    // Если идет загрузка дефолтных креаторов, показываем индикатор загрузки
    if (_isLoadingDefaultCreators && recentCreators.isEmpty) {
      return SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.purple.withOpacity(0.3),
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Загрузка...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }
    
    // Если нет последних поисков, показываем заглушку
    if (recentCreators.isEmpty) {
      return SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 5,
          itemBuilder: (context, index) {
            final placeholderNames = ['Sophia', 'Ethan', 'Olivia', 'Noah', 'Ava'];
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.purple.withOpacity(0.3),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    placeholderNames[index],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: recentCreators.length,
        itemBuilder: (context, index) {
          final creator = recentCreators[index];
          return GestureDetector(
            onTap: () {
              // При клике переходим на экран Discover с этим креатором
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DiscoverScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey[800],
                    backgroundImage: creator.image != null
                        ? NetworkImage(creator.image!)
                        : null,
                    child: creator.image == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 30,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 60,
                    child: Text(
                      creator.fullName ?? creator.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContentCard({
    required String category,
    required String title,
    required String description,
    required Color imageColor,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      color: Colors.purple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5DC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: imageColor,
                size: 40,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Поиск топовых Reels...',
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: Colors.grey[400],
            size: 20,
          ),
          suffixIcon: _isSearching
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: const Color(0xFF252641),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildReelCard(BuildContext context, ReelsAnalytics reel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReelsDetailScreen(shortcode: reel.shortcode),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      reel.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getViralScoreColor(reel.viralScore),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${reel.viralScore.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildMetric(Icons.visibility, _formatNumber(reel.views), Colors.white),
                  const SizedBox(width: 24),
                  _buildMetric(Icons.favorite, _formatNumber(reel.likes), Colors.white),
                  const SizedBox(width: 24),
                  _buildMetric(Icons.comment, _formatNumber(reel.comments), Colors.white),
                  const SizedBox(width: 24),
                  _buildMetric(Icons.share, _formatNumber(reel.shares), Colors.white),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Удержание: ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.grey[700],
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: reel.retentionRate / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getRetentionColor(reel.retentionRate),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${reel.retentionRate.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: reel.emotionalTriggers.map((trigger) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTriggerColor(trigger.type).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getTriggerColor(trigger.type).withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getTriggerIcon(trigger.type),
                          size: 14,
                          color: _getTriggerColor(trigger.type),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getTriggerEmoji(trigger.type),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'Опубликовано: ${_formatDate(reel.createdAt)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(BuildContext context, List<ReelsAnalytics> reels) {
    final totalViews = reels.fold<int>(
      0,
      (sum, reel) => sum + reel.views,
    );
    final avgViralScore = reels.isEmpty
        ? 0.0
        : reels.fold<double>(
                0.0, (sum, reel) => sum + reel.viralScore) /
            reels.length;
    final avgRetention = reels.isEmpty
        ? 0.0
        : reels.fold<double>(
                0.0, (sum, reel) => sum + reel.retentionRate) /
            reels.length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Всего просмотров',
            _formatNumber(totalViews),
            Icons.visibility,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Средний вирусный счет',
            '${avgViralScore.toStringAsFixed(1)}%',
            Icons.trending_up,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Среднее удержание',
            '${avgRetention.toStringAsFixed(1)}%',
            Icons.graphic_eq,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Результатов не найдено',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Попробуйте другой запрос',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Color _getViralScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  Color _getRetentionColor(double retention) {
    if (retention >= 75) return Colors.green;
    if (retention >= 50) return Colors.orange;
    return Colors.red;
  }

  String _getTriggerEmoji(String type) {
    switch (type) {
      case 'surprise':
        return 'Удивление';
      case 'curiosity':
        return 'Любопытство';
      case 'warmth':
        return 'Теплота';
      case 'excitement':
        return 'Возбуждение';
      default:
        return type;
    }
  }

  Color _getTriggerColor(String type) {
    switch (type) {
      case 'surprise':
        return Colors.purple;
      case 'curiosity':
        return Colors.blue;
      case 'warmth':
        return Colors.red;
      case 'excitement':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getTriggerIcon(String type) {
    switch (type) {
      case 'surprise':
        return Icons.auto_awesome;
      case 'curiosity':
        return Icons.question_mark;
      case 'warmth':
        return Icons.favorite;
      case 'excitement':
        return Icons.local_fire_department;
      default:
        return Icons.tag;
    }
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}


