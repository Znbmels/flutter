import 'package:flutter/material.dart';
import '../models/reels_analytics.dart';
import 'reels_detail_screen.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reels = MockData.getMockReels();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1B2E),
      appBar: AppBar(
        title: const Text(
          'Analytics',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Общая статистика
            const Text(
              'Общая статистика',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            _buildOverallStats(reels),
            const SizedBox(height: 32),
            // График по дням
            const Text(
              'Активность за неделю',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            _buildWeeklyChart(),
            const SizedBox(height: 32),
            // Топ Reels
            const Text(
              'Лучшие показатели',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ...reels.map((reel) => _buildAnalyticsCard(context, reel)),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallStats(List<ReelsAnalytics> reels) {
    final totalViews = reels.fold<int>(0, (sum, reel) => sum + reel.views);
    final totalLikes = reels.fold<int>(0, (sum, reel) => sum + reel.likes);
    final avgRetention = reels.isEmpty
        ? 0.0
        : reels.fold<double>(0.0, (sum, reel) => sum + reel.retentionRate) /
            reels.length;
    final avgViral = reels.isEmpty
        ? 0.0
        : reels.fold<double>(0.0, (sum, reel) => sum + reel.viralScore) /
            reels.length;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        _buildStatBox(
          'Всего просмотров',
          _formatNumber(totalViews),
          Icons.visibility,
          Colors.blue,
        ),
        _buildStatBox(
          'Всего лайков',
          _formatNumber(totalLikes),
          Icons.favorite,
          Colors.red,
        ),
        _buildStatBox(
          'Среднее удержание',
          '${avgRetention.toStringAsFixed(1)}%',
          Icons.graphic_eq,
          Colors.orange,
        ),
        _buildStatBox(
          'Средний вирусный счет',
          '${avgViral.toStringAsFixed(1)}%',
          Icons.trending_up,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildStatBox(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final weekData = [120, 180, 150, 220, 190, 240, 200];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс']
                  .map((day) => Text(
                        day,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: weekData.map((value) {
                  final maxValue = weekData.reduce((a, b) => a > b ? a : b);
                  final height = (value / maxValue) * 130;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                        Container(
                        width: 30,
                        height: height,
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value.toString(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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
    );
  }

  Widget _buildAnalyticsCard(BuildContext context, ReelsAnalytics reel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                        fontSize: 16,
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
                  _buildMiniMetric(Icons.visibility, _formatNumber(reel.views)),
                  const SizedBox(width: 16),
                  _buildMiniMetric(Icons.favorite, _formatNumber(reel.likes)),
                  const SizedBox(width: 16),
                  _buildMiniMetric(
                    Icons.graphic_eq,
                    '${reel.retentionRate.toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniMetric(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Color _getViralScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

