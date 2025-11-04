import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/reels_analytics.dart';
import '../models/video_data.dart';
import '../models/reel_search_response.dart';
import '../services/reel_search_service.dart';
import '../services/reel_analysis_service.dart';
import 'reels_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ReelSearchService _reelSearchService = ReelSearchService();
  final ReelAnalysisService _reelAnalysisService = ReelAnalysisService();
  
  List<VideoData> _foundReels = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentSearchQuery;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchReels(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _foundReels = [];
        _errorMessage = null;
        _currentSearchQuery = null;
      });
      return;
    }

    final searchQuery = query.trim();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentSearchQuery = searchQuery;
    });

    try {
      // Поиск рилсов через API поиска
      final searchResponse = await _reelSearchService.searchReels(searchQuery, limit: 10);

      if (searchResponse == null || searchResponse.hits.isEmpty) {
        setState(() {
          _errorMessage = 'Рилсы по запросу "$searchQuery" не найдены';
          _isLoading = false;
          _foundReels = [];
        });
        return;
      }

      // Загружаем данные для каждого найденного рилса параллельно
      final futures = searchResponse.hits
          .map((hit) => _reelAnalysisService.getVideoData(hit.shortcode))
          .toList();

      final results = await Future.wait(futures);

      final reelsData = results
          .whereType<VideoData>()
          .toList();

      setState(() {
        _foundReels = reelsData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Ошибка при поиске: $e';
        _isLoading = false;
        _foundReels = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1B2E),
      appBar: AppBar(
        title: const Text(
          'Discover',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFF1A1B2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Поиск
                StatefulBuilder(
                  builder: (context, setStateLocal) {
                    return TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                    hintText: 'Введите запрос для поиска рилсов (например: фитнес)',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF252641),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              setStateLocal(() {});
                              setState(() {});
                              _searchReels('');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setStateLocal(() {});
                  },
                  onSubmitted: (value) {
                    _searchReels(value);
                  },
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Кнопка поиска
                ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () => _searchReels(_searchController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Поиск'),
                ),
                const SizedBox(height: 24),
                // Результаты поиска
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (_foundReels.isNotEmpty) ...[
                  // Заголовок результатов поиска
                  if (_currentSearchQuery != null)
                    Text(
                      'Результаты поиска "${_currentSearchQuery}" (${_foundReels.length})',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  const SizedBox(height: 16),
                  // Список найденных риелсов
                  ..._foundReels.map((videoData) => _buildReelCard(videoData)),
                ] else if (!_isLoading && _searchController.text.isEmpty) ...[
                  // Заголовок по умолчанию
                  const Text(
                    'Поиск рилсов',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Введите запрос для поиска (например: фитнес, психология, кулинария)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildReelCard(VideoData videoData) {
    final reel = videoData.reel;
    // Используем spritesheet_url как приоритетное изображение, если нет - thumbnail_url
    final imageUrl = reel.spritesheetUrl ?? reel.thumbnailUrl;
    
    return InkWell(
      onTap: () => _openReelAnalysis(context, reel.shortcode),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF252641),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Spritesheet или thumbnail риелса
            if (imageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: Colors.grey[800],
                      child: const Icon(Icons.image, color: Colors.grey, size: 50),
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Caption
                  if (reel.caption != null && reel.caption!.isNotEmpty)
                    Text(
                      reel.caption!.length > 100
                          ? '${reel.caption!.substring(0, 100)}...'
                          : reel.caption!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 12),
                  // Статистика
                  Row(
                    children: [
                      if (reel.viewCount != null) ...[
                        Icon(Icons.visibility, size: 16, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          '${_formatNumber(reel.viewCount!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      if (reel.likeCount != null) ...[
                        Icon(Icons.favorite, size: 16, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          '${_formatNumber(reel.likeCount!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      if (reel.commentCount != null) ...[
                        Icon(Icons.comment, size: 16, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          '${_formatNumber(reel.commentCount!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (reel.postedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _formatDate(reel.postedAt!),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Кнопка для анализа
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => _openReelAnalysis(context, reel.shortcode),
                        icon: const Icon(Icons.analytics, size: 16),
                        label: const Text('Анализ'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openReelAnalysis(BuildContext context, String shortcode) async {
    // Показываем индикатор загрузки
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Загрузка анализа...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final analysis = await _reelAnalysisService.getReelAnalysis(shortcode);

      if (context.mounted) {
        Navigator.pop(context); // Закрываем индикатор загрузки

        if (analysis != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReelsDetailScreen(shortcode: shortcode),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Не удалось загрузить анализ риелса'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Закрываем индикатор загрузки
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} год(ов) назад';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} месяц(ев) назад';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} день(ей) назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} час(ов) назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} минут(ы) назад';
    } else {
      return 'Только что';
    }
  }
}

