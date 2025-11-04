import 'package:flutter/material.dart';
import '../models/reels_analytics.dart';
import '../services/reel_analysis_service.dart';

class ReelsDetailScreen extends StatefulWidget {
  final String shortcode;

  const ReelsDetailScreen({super.key, required this.shortcode});

  @override
  State<ReelsDetailScreen> createState() => _ReelsDetailScreenState();
}

class _ReelsDetailScreenState extends State<ReelsDetailScreen> {
  final ReelAnalysisService _reelAnalysisService = ReelAnalysisService();
  ReelsAnalytics? _reel;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReelAnalysis();
  }

  Future<void> _loadReelAnalysis() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final analysis = await _reelAnalysisService.getReelAnalysis(widget.shortcode);

      if (mounted) {
        setState(() {
          _reel = analysis;
          _isLoading = false;
          if (analysis == null) {
            _errorMessage = 'Не удалось загрузить анализ риелса';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Ошибка при загрузке анализа: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1B2E),
      appBar: AppBar(
        title: Text(
          _reel?.title ?? 'Анализ риелса',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFF1A1B2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadReelAnalysis,
                          child: const Text('Повторить'),
                        ),
                      ],
                    ),
                  ),
                )
              : _reel == null
                  ? const Center(
                      child: Text(
                        'Данные анализа недоступны',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Заголовок и вирусный счет
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFF252641),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _reel!.title,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getViralScoreColor(_reel!.viralScore),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'Вирусный счет: ${_reel!.viralScore.toStringAsFixed(1)}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Retention Rate: ${_reel!.retentionRate.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[400],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Опубликовано: ${_formatDate(_reel!.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Метрики
                          const Text(
                            'Основные метрики',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildMetricsGrid(context),
                          const SizedBox(height: 24),
                          // График удержания
                          const Text(
                            'Удержание аудитории',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFF252641),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Среднее удержание: ${_reel!.retentionRate.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 200,
                                  child: _buildRetentionChart(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Эмоциональные триггеры
                          if (_reel!.emotionalTriggers.isNotEmpty) ...[
                            const Text(
                              'Эмоциональные триггеры',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: const Color(0xFF252641),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: _reel!.emotionalTriggers.map((trigger) {
                                  return _buildTriggerItem(trigger);
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          // Слабые места
                          if (_reel!.weakPoints.isNotEmpty) ...[
                            const Text(
                              'Слабые места',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: _reel!.weakPoints.map((point) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.warning,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            point,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          // Рекомендации
                          if (_reel!.recommendations.isNotEmpty) ...[
                            const Text(
                              'Рекомендации по улучшению',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: _reel!.recommendations.asMap().entries.map((entry) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${entry.key + 1}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            entry.value,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context) {
    if (_reel == null) return const SizedBox.shrink();
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        _buildMetricCard(
          'Просмотры',
          _formatNumber(_reel!.views),
          Icons.visibility,
          Colors.blue,
        ),
        _buildMetricCard(
          'Лайки',
          _formatNumber(_reel!.likes),
          Icons.favorite,
          Colors.red,
        ),
        _buildMetricCard(
          'Комментарии',
          _formatNumber(_reel!.comments),
          Icons.comment,
          Colors.orange,
        ),
        _buildMetricCard(
          'Репосты',
          _formatNumber(_reel!.shares),
          Icons.share,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252641),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRetentionChart() {
    if (_reel == null) return const SizedBox.shrink();
    
    final maxRetention = 100.0;
    final points = _reel!.retentionPoints;

    return CustomPaint(
      painter: RetentionChartPainter(
        points: points,
        maxRetention: maxRetention,
      ),
      child: Container(),
    );
  }

  Widget _buildTriggerItem(EmotionalTrigger trigger) {
    if (_reel == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getTriggerColor(trigger.type).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getTriggerIcon(trigger.type),
              color: _getTriggerColor(trigger.type),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTriggerEmoji(trigger.type),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Момент: ${trigger.timestamp}с | Интенсивность: ${(trigger.intensity * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: trigger.intensity,
              child: Container(
                decoration: BoxDecoration(
                  color: _getTriggerColor(trigger.type),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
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

  String _getTriggerEmoji(String type) {
    switch (type) {
      case 'surprise':
        return '😲 Удивление';
      case 'curiosity':
        return '🤔 Любопытство';
      case 'warmth':
        return '❤️ Теплота';
      case 'excitement':
        return '🔥 Возбуждение';
      default:
        return type;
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

// Кастомный painter для графика удержания
class RetentionChartPainter extends CustomPainter {
  final List<RetentionPoint> points;
  final double maxRetention;

  RetentionChartPainter({
    required this.points,
    required this.maxRetention,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = Colors.blue.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final dropOffPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill
      ..strokeWidth = 3;

    final path = Path();
    final fillPath = Path();

    final maxTime = points.last.timestamp.toDouble();
    final padding = 40.0;
    final chartWidth = size.width - padding * 2;
    final chartHeight = size.height - padding * 2;

    // Рисуем линии сетки и подписи
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Горизонтальные линии
    for (int i = 0; i <= 4; i++) {
      final y = padding + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${100 - i * 25}%',
          style: TextStyle(color: Colors.grey[600], fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(0, y - 6));
    }

    // Вертикальные линии
    for (int i = 0; i <= 3; i++) {
      final x = padding + (chartWidth / 3) * i;
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, size.height - padding),
        gridPaint,
      );
      if (i > 0) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${(maxTime / 3 * i).toStringAsFixed(0)}с',
            style: TextStyle(color: Colors.grey[600], fontSize: 10),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x - 10, size.height - padding + 5));
      }
    }

    // Рисуем график
    bool isFirst = true;
    for (final point in points) {
      final x = padding + (point.timestamp / maxTime) * chartWidth;
      final y = padding +
          chartHeight -
          (point.retention / maxRetention) * chartHeight;

      if (isFirst) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height - padding);
        fillPath.lineTo(x, y);
        isFirst = false;
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      // Отмечаем точки падения
      if (point.isDropOff) {
        canvas.drawCircle(
          Offset(x, y),
          5,
          dropOffPaint,
        );
      }
    }

    fillPath.lineTo(size.width - padding, size.height - padding);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Рисуем точки
    for (final point in points) {
      final x = padding + (point.timestamp / maxTime) * chartWidth;
      final y = padding +
          chartHeight -
          (point.retention / maxRetention) * chartHeight;

      canvas.drawCircle(
        Offset(x, y),
        4,
        Paint()
          ..color = point.isDropOff ? Colors.red : Colors.blue
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

