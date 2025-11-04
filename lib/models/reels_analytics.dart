// Модели данных для аналитики Reels

class ReelsAnalytics {
  final String id;
  final String shortcode;
  final String title;
  final String thumbnailUrl;
  final DateTime createdAt;
  final int views;
  final int likes;
  final int comments;
  final int shares;
  final double retentionRate;
  final double viralScore;
  final List<EmotionalTrigger> emotionalTriggers;
  final List<RetentionPoint> retentionPoints;
  final List<String> recommendations;
  final List<String> weakPoints;

  ReelsAnalytics({
    required this.id,
    required this.shortcode,
    required this.title,
    required this.thumbnailUrl,
    required this.createdAt,
    required this.views,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.retentionRate,
    required this.viralScore,
    required this.emotionalTriggers,
    required this.retentionPoints,
    required this.recommendations,
    required this.weakPoints,
  });
}

class EmotionalTrigger {
  final String type; // 'surprise', 'curiosity', 'warmth', 'excitement'
  final double intensity; // 0.0 - 1.0
  final int timestamp; // секунды от начала видео

  EmotionalTrigger({
    required this.type,
    required this.intensity,
    required this.timestamp,
  });
}

class RetentionPoint {
  final int timestamp; // секунды от начала видео
  final double retention; // процент удержания на этом моменте
  final bool isDropOff; // момент, когда зрители пролистывают

  RetentionPoint({
    required this.timestamp,
    required this.retention,
    required this.isDropOff,
  });
}

// Моки данных для демонстрации
class MockData {
  static List<ReelsAnalytics> getMockReels() {
    return [
      ReelsAnalytics(
        id: '1',
        shortcode: 'MOCK1',
        title: 'Риелс про путешествия',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        views: 125000,
        likes: 8900,
        comments: 450,
        shares: 320,
        retentionRate: 78.5,
        viralScore: 92.3,
        emotionalTriggers: [
          EmotionalTrigger(type: 'surprise', intensity: 0.9, timestamp: 5),
          EmotionalTrigger(type: 'curiosity', intensity: 0.85, timestamp: 12),
          EmotionalTrigger(type: 'warmth', intensity: 0.7, timestamp: 18),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 3, retention: 95.0, isDropOff: false),
          RetentionPoint(timestamp: 5, retention: 88.0, isDropOff: false),
          RetentionPoint(timestamp: 8, retention: 82.0, isDropOff: true),
          RetentionPoint(timestamp: 12, retention: 75.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 78.5, isDropOff: false),
        ],
        recommendations: [
          'Улучшить начало видео - добавить хук в первые 2 секунды',
          'Увеличить эмоциональное воздействие на отметке 8 секунд',
          'Добавить больше элементов удивления в середину',
        ],
        weakPoints: [
          'Резкое падение удержания на 8 секунде (-10%)',
          'Низкая вовлеченность в комментариях',
        ],
      ),
      ReelsAnalytics(
        id: '2',
        shortcode: 'MOCK2',
        title: 'Обучающий контент',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        views: 45000,
        likes: 3200,
        comments: 180,
        shares: 95,
        retentionRate: 65.2,
        viralScore: 68.5,
        emotionalTriggers: [
          EmotionalTrigger(type: 'curiosity', intensity: 0.8, timestamp: 3),
          EmotionalTrigger(type: 'excitement', intensity: 0.6, timestamp: 10),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 2, retention: 90.0, isDropOff: false),
          RetentionPoint(timestamp: 5, retention: 75.0, isDropOff: true),
          RetentionPoint(timestamp: 10, retention: 68.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 65.2, isDropOff: false),
        ],
        recommendations: [
          'Сделать начало более захватывающим',
          'Добавить визуальные эффекты на 5 секунде',
          'Увеличить темп повествования',
        ],
        weakPoints: [
          'Слишком медленное начало',
          'Падение удержания на 5 секунде (-15%)',
        ],
      ),
      ReelsAnalytics(
        id: '3',
        shortcode: 'MOCK3',
        title: 'Развлекательный контент',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        views: 89000,
        likes: 6700,
        comments: 520,
        shares: 280,
        retentionRate: 85.3,
        viralScore: 88.7,
        emotionalTriggers: [
          EmotionalTrigger(type: 'surprise', intensity: 0.95, timestamp: 2),
          EmotionalTrigger(type: 'warmth', intensity: 0.8, timestamp: 7),
          EmotionalTrigger(type: 'excitement', intensity: 0.85, timestamp: 14),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 2, retention: 98.0, isDropOff: false),
          RetentionPoint(timestamp: 5, retention: 92.0, isDropOff: false),
          RetentionPoint(timestamp: 10, retention: 88.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 85.3, isDropOff: false),
        ],
        recommendations: [
          'Отличный вирусный потенциал',
          'Можно добавить призыв к действию в конце',
        ],
        weakPoints: [],
      ),
    ];
  }

  // Моки топовых вирусных Reels для поиска
  static List<ReelsAnalytics> getTopViralReels() {
    return [
      ReelsAnalytics(
        id: 'top1',
        shortcode: 'TOP1',
        title: 'Тренд путешествия 2025',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        views: 1250000,
        likes: 95000,
        comments: 4500,
        shares: 3200,
        retentionRate: 92.5,
        viralScore: 96.8,
        emotionalTriggers: [
          EmotionalTrigger(type: 'surprise', intensity: 0.98, timestamp: 3),
          EmotionalTrigger(type: 'curiosity', intensity: 0.95, timestamp: 8),
          EmotionalTrigger(type: 'excitement', intensity: 0.92, timestamp: 12),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 3, retention: 98.0, isDropOff: false),
          RetentionPoint(timestamp: 6, retention: 96.0, isDropOff: false),
          RetentionPoint(timestamp: 12, retention: 94.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 92.5, isDropOff: false),
        ],
        recommendations: [
          'Идеальный пример вирусного контента',
          'Отличное использование эмоциональных триггеров',
        ],
        weakPoints: [],
      ),
      ReelsAnalytics(
        id: 'top2',
        shortcode: 'TOP2',
        title: 'Лайфхаки для продуктивности',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        views: 890000,
        likes: 72000,
        comments: 3800,
        shares: 2100,
        retentionRate: 88.3,
        viralScore: 91.5,
        emotionalTriggers: [
          EmotionalTrigger(type: 'curiosity', intensity: 0.9, timestamp: 2),
          EmotionalTrigger(type: 'surprise', intensity: 0.85, timestamp: 7),
          EmotionalTrigger(type: 'warmth', intensity: 0.75, timestamp: 14),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 2, retention: 96.0, isDropOff: false),
          RetentionPoint(timestamp: 5, retention: 92.0, isDropOff: false),
          RetentionPoint(timestamp: 10, retention: 90.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 88.3, isDropOff: false),
        ],
        recommendations: [
          'Высокое удержание аудитории',
          'Отличный контент для массовой аудитории',
        ],
        weakPoints: [],
      ),
      ReelsAnalytics(
        id: 'top3',
        shortcode: 'TOP3',
        title: 'Мотивационный контент',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        views: 650000,
        likes: 58000,
        comments: 2900,
        shares: 1800,
        retentionRate: 85.7,
        viralScore: 89.2,
        emotionalTriggers: [
          EmotionalTrigger(type: 'warmth', intensity: 0.92, timestamp: 5),
          EmotionalTrigger(type: 'excitement', intensity: 0.88, timestamp: 10),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 3, retention: 94.0, isDropOff: false),
          RetentionPoint(timestamp: 6, retention: 90.0, isDropOff: false),
          RetentionPoint(timestamp: 12, retention: 87.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 85.7, isDropOff: false),
        ],
        recommendations: [
          'Сильный эмоциональный отклик',
          'Хорошо структурированный контент',
        ],
        weakPoints: [],
      ),
      ReelsAnalytics(
        id: 'top4',
        shortcode: 'TOP4',
        title: 'Образовательный контент про AI',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        views: 520000,
        likes: 45000,
        comments: 2200,
        shares: 1400,
        retentionRate: 82.4,
        viralScore: 86.8,
        emotionalTriggers: [
          EmotionalTrigger(type: 'curiosity', intensity: 0.93, timestamp: 4),
          EmotionalTrigger(type: 'surprise', intensity: 0.8, timestamp: 9),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 2, retention: 93.0, isDropOff: false),
          RetentionPoint(timestamp: 6, retention: 88.0, isDropOff: false),
          RetentionPoint(timestamp: 10, retention: 85.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 82.4, isDropOff: false),
        ],
        recommendations: [
          'Популярная тематика',
          'Хорошее объяснение сложных концепций',
        ],
        weakPoints: [],
      ),
      ReelsAnalytics(
        id: 'top5',
        shortcode: 'TOP5',
        title: 'Красивые места планеты',
        thumbnailUrl: 'https://via.placeholder.com/300',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        views: 780000,
        likes: 68000,
        comments: 3400,
        shares: 2400,
        retentionRate: 87.9,
        viralScore: 90.5,
        emotionalTriggers: [
          EmotionalTrigger(type: 'surprise', intensity: 0.97, timestamp: 1),
          EmotionalTrigger(type: 'warmth', intensity: 0.89, timestamp: 6),
          EmotionalTrigger(type: 'excitement', intensity: 0.86, timestamp: 11),
        ],
        retentionPoints: [
          RetentionPoint(timestamp: 0, retention: 100.0, isDropOff: false),
          RetentionPoint(timestamp: 1, retention: 99.0, isDropOff: false),
          RetentionPoint(timestamp: 5, retention: 93.0, isDropOff: false),
          RetentionPoint(timestamp: 10, retention: 90.0, isDropOff: false),
          RetentionPoint(timestamp: 15, retention: 87.9, isDropOff: false),
        ],
        recommendations: [
          'Визуально привлекательный контент',
          'Отличное начало с мощным хуком',
        ],
        weakPoints: [],
      ),
    ];
  }
}

