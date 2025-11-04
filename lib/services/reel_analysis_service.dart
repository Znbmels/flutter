// Сервис для работы с API анализа рилсов
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/reels_analytics.dart';
import '../models/video_data.dart';

class ReelAnalysisService {
  static const String _baseUrl = 'http://65.21.210.122:8006';
  static const String _getVideoUrl = 'https://api.recreate.video/getVideo';
  
  // Базовые заголовки для авторизации
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Получить информацию о рилсе по shortcode
  Future<VideoData?> getVideoData(String shortcode) async {
    try {
      final String apiUrl;
      if (kIsWeb) {
        final encodedUrl = Uri.encodeComponent('$_getVideoUrl/$shortcode');
        apiUrl = 'https://api.allorigins.win/get?url=$encodedUrl';
      } else {
        apiUrl = '$_getVideoUrl/$shortcode';
      }

      final url = Uri.parse(apiUrl);
      final response = await http.get(
        url,
        headers: {
          ..._headers,
          'x-recreate-api-key': 'c4d8f9395abc4e42ff55040f4496d52c',
        },
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          return http.Response('', 408);
        },
      );

      if (response.statusCode == 200) {
        dynamic jsonData;
        if (kIsWeb) {
          final proxyResponse = json.decode(response.body);
          if (proxyResponse['contents'] != null) {
            jsonData = json.decode(proxyResponse['contents']);
          } else {
            return null;
          }
        } else {
          jsonData = json.decode(response.body);
        }

        return VideoData.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting video data: $e');
      return null;
    }
  }

  // Получить детальный анализ рилса через реальные API
  Future<ReelsAnalytics?> getReelAnalysis(String shortcode) async {
    try {
      // Сначала получаем базовую информацию о рилсе
      final videoData = await getVideoData(shortcode);
      if (videoData == null) return null;

      // Используем reel_id или shortcode как video_id
      // Пробуем разные варианты video_id
      final videoIdOptions = [
        videoData.reel.reelId.isNotEmpty ? videoData.reel.reelId : null,
        shortcode,
      ].whereType<String>().toList();

      String? videoId;
      Map<String, dynamic>? aboutReel;
      Map<String, dynamic>? emotionalPeaks;
      Map<String, dynamic>? audienceInsight;

      // Пробуем найти работающий video_id
      for (final id in videoIdOptions) {
        // Получаем данные из всех трех API параллельно
        final results = await Future.wait([
          _getAboutThisReel(id, videoData.reel.transcription),
          _getEmotionalPeaks(id, videoData.reel.transcription),
          _getAudienceInsight(id, videoData.reel.transcription),
        ]);

        aboutReel = results[0];
        emotionalPeaks = results[1];
        audienceInsight = results[2];

        // Если хотя бы один API вернул данные, используем этот video_id
        if (aboutReel != null || emotionalPeaks != null || audienceInsight != null) {
          videoId = id;
          break;
        }
      }

      // Объединяем все данные для создания полного анализа
      return _convertToReelsAnalytics(
        videoData, 
        aboutReel, 
        emotionalPeaks, 
        audienceInsight,
      );
    } catch (e) {
      debugPrint('Error getting reel analysis: $e');
      // Если анализ недоступен, возвращаем базовую информацию из videoData
      final videoData = await getVideoData(shortcode);
      if (videoData != null) {
        return _convertToReelsAnalytics(videoData, null, null, null);
      }
      return null;
    }
  }

  // Получить информацию "About this reel"
  Future<Map<String, dynamic>?> _getAboutThisReel(String videoId, String? transcription) async {
    try {
      // Пробуем GET запрос
      var url = Uri.parse('$_baseUrl/api/about-this-reel-lite').replace(
        queryParameters: {'video_id': videoId},
      );

      var response = await http.get(
        url,
        headers: {
          ..._headers,
          'Authorization': 'Basic ${base64Encode(utf8.encode('admin:swagger123'))}',
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('', 408),
      );

      // Если GET не работает, пробуем POST с transcription
      if (response.statusCode != 200) {
        url = Uri.parse('$_baseUrl/api/about-this-reel-lite');
        final requestBody = {
          'video_id': videoId,
          if (transcription != null && transcription.isNotEmpty) 'transcription': transcription,
        };
        response = await http.post(
          url,
          headers: {
            ..._headers,
            'Authorization': 'Basic ${base64Encode(utf8.encode('admin:swagger123'))}',
          },
          body: json.encode(requestBody),
        ).timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('', 408),
        );
      }

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        // Проверяем есть ли ошибка в ответе
        if (responseData is Map && responseData.containsKey('detail')) {
          debugPrint('API error: ${responseData['detail']}');
          return null;
        }
        return responseData as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting about-this-reel: $e');
      return null;
    }
  }

  // Получить эмоциональные пики
  Future<Map<String, dynamic>?> _getEmotionalPeaks(String videoId, String? transcription) async {
    try {
      // Пробуем GET запрос
      var url = Uri.parse('$_baseUrl/api/emotional-peaks-lite').replace(
        queryParameters: {'video_id': videoId},
      );

      var response = await http.get(
        url,
        headers: {
          ..._headers,
          'Authorization': 'Basic ${base64Encode(utf8.encode('admin:swagger123'))}',
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('', 408),
      );

      // Если GET не работает, пробуем POST с transcription
      if (response.statusCode != 200) {
        url = Uri.parse('$_baseUrl/api/emotional-peaks-lite');
        final requestBody = {
          'video_id': videoId,
          if (transcription != null && transcription.isNotEmpty) 'transcription': transcription,
        };
        response = await http.post(
          url,
          headers: {
            ..._headers,
            'Authorization': 'Basic ${base64Encode(utf8.encode('admin:swagger123'))}',
          },
          body: json.encode(requestBody),
        ).timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('', 408),
        );
      }

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        // Проверяем есть ли ошибка в ответе
        if (responseData is Map && responseData.containsKey('detail')) {
          debugPrint('API error: ${responseData['detail']}');
          return null;
        }
        return responseData as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting emotional-peaks: $e');
      return null;
    }
  }

  // Получить audience insights
  Future<Map<String, dynamic>?> _getAudienceInsight(String videoId, String? transcription) async {
    try {
      // Пробуем GET запрос
      var url = Uri.parse('$_baseUrl/api/audience-insight-lite2').replace(
        queryParameters: {'video_id': videoId},
      );

      var response = await http.get(
        url,
        headers: {
          ..._headers,
          'Authorization': 'Basic ${base64Encode(utf8.encode('admin:swagger123'))}',
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('', 408),
      );

      // Если GET не работает, пробуем POST с transcription
      if (response.statusCode != 200) {
        url = Uri.parse('$_baseUrl/api/audience-insight-lite2');
        final requestBody = {
          'video_id': videoId,
          if (transcription != null && transcription.isNotEmpty) 'transcription': transcription,
        };
        response = await http.post(
          url,
          headers: {
            ..._headers,
            'Authorization': 'Basic ${base64Encode(utf8.encode('admin:swagger123'))}',
          },
          body: json.encode(requestBody),
        ).timeout(
          const Duration(seconds: 15),
          onTimeout: () => http.Response('', 408),
        );
      }

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        // Проверяем есть ли ошибка в ответе
        if (responseData is Map && responseData.containsKey('detail')) {
          debugPrint('API error: ${responseData['detail']}');
          return null;
        }
        return responseData as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting audience-insight: $e');
      return null;
    }
  }

  // Конвертировать VideoData в ReelsAnalytics с данными из реальных API
  ReelsAnalytics _convertToReelsAnalytics(
    VideoData videoData,
    Map<String, dynamic>? aboutReel,
    Map<String, dynamic>? emotionalPeaks,
    Map<String, dynamic>? audienceInsight,
  ) {
    final reel = videoData.reel;
    
    // Извлекаем данные из about-this-reel API
    final retentionRate = aboutReel?['retention_rate']?.toDouble() ?? 
                          aboutReel?['average_retention']?.toDouble() ?? 0.0;
    final viralScore = aboutReel?['viral_score']?.toDouble() ?? 
                       aboutReel?['engagement_score']?.toDouble() ?? 
                       _calculateViralScore(reel);
    
    // Извлекаем рекомендации и слабые места
    final recommendations = _parseList(aboutReel?['recommendations']) +
                           _parseList(aboutReel?['suggestions']) +
                           _parseList(aboutReel?['tips']);
    final weakPoints = _parseList(aboutReel?['weak_points']) +
                      _parseList(aboutReel?['issues']) +
                      _parseList(aboutReel?['problems']);

    // Извлекаем эмоциональные триггеры из emotional-peaks API
    List<EmotionalTrigger> emotionalTriggers = [];
    if (emotionalPeaks != null) {
      // Парсим эмоциональные пики
      if (emotionalPeaks['peaks'] != null && emotionalPeaks['peaks'] is List) {
        emotionalTriggers = _parseEmotionalPeaks(emotionalPeaks['peaks']);
      } else if (emotionalPeaks['emotional_triggers'] != null) {
        emotionalTriggers = _parseEmotionalTriggers(emotionalPeaks['emotional_triggers']);
      } else {
        // Пробуем найти любые эмоциональные данные
        emotionalTriggers = _parseEmotionalTriggers(emotionalPeaks);
      }
    }

    // Извлекаем retention points
    List<RetentionPoint> retentionPoints = [];
    if (aboutReel != null && aboutReel['retention_points'] != null) {
      retentionPoints = _parseRetentionPoints(aboutReel['retention_points']);
    } else if (aboutReel != null && aboutReel['retention_data'] != null) {
      retentionPoints = _parseRetentionPoints(aboutReel['retention_data']);
    } else {
      // Генерируем базовые точки на основе duration
      retentionPoints = _generateBasicRetentionPoints(reel.videoDuration ?? 30);
    }

    return ReelsAnalytics(
      id: reel.reelId,
      shortcode: reel.shortcode,
      title: reel.caption ?? 'Reel ${reel.shortcode}',
      thumbnailUrl: reel.thumbnailUrl ?? '',
      createdAt: reel.postedAt ?? DateTime.now(),
      views: reel.viewCount ?? 0,
      likes: reel.likeCount ?? 0,
      comments: reel.commentCount ?? 0,
      shares: reel.repostCount ?? 0,
      retentionRate: retentionRate > 0 ? retentionRate : _calculateRetentionRate(reel),
      viralScore: viralScore > 0 ? viralScore : _calculateViralScore(reel),
      emotionalTriggers: emotionalTriggers.isNotEmpty 
          ? emotionalTriggers 
          : _generateBasicEmotionalTriggers(reel.videoDuration ?? 30),
      retentionPoints: retentionPoints.isNotEmpty 
          ? retentionPoints 
          : _generateBasicRetentionPoints(reel.videoDuration ?? 30),
      recommendations: recommendations.isNotEmpty 
          ? recommendations 
          : _generateBasicRecommendations(reel),
      weakPoints: weakPoints,
    );
  }

  // Парсинг эмоциональных пиков
  List<EmotionalTrigger> _parseEmotionalPeaks(dynamic peaks) {
    if (peaks == null || peaks is! List) return [];
    
    return peaks.map<EmotionalTrigger>((peak) {
      return EmotionalTrigger(
        type: peak['emotion'] ?? peak['type'] ?? 'excitement',
        intensity: (peak['intensity'] ?? peak['score'] ?? 0.0).toDouble(),
        timestamp: peak['timestamp'] ?? peak['time'] ?? 0,
      );
    }).toList();
  }

  // Парсинг эмоциональных триггеров из анализа
  List<EmotionalTrigger> _parseEmotionalTriggers(dynamic data) {
    if (data == null || data is! List) return [];
    
    return data.map<EmotionalTrigger>((item) {
      return EmotionalTrigger(
        type: item['type'] ?? 'unknown',
        intensity: (item['intensity'] ?? 0.0).toDouble(),
        timestamp: item['timestamp'] ?? 0,
      );
    }).toList();
  }

  // Парсинг точек удержания из анализа
  List<RetentionPoint> _parseRetentionPoints(dynamic data) {
    if (data == null || data is! List) return [];
    
    return data.map<RetentionPoint>((item) {
      return RetentionPoint(
        timestamp: item['timestamp'] ?? 0,
        retention: (item['retention'] ?? 0.0).toDouble(),
        isDropOff: item['is_drop_off'] ?? false,
      );
    }).toList();
  }

  // Парсинг списка строк
  List<String> _parseList(dynamic data) {
    if (data == null || data is! List) return [];
    return data.map<String>((item) => item.toString()).toList();
  }

  // Генерация базовых точек удержания
  List<RetentionPoint> _generateBasicRetentionPoints(double duration) {
    final points = <RetentionPoint>[];
    final step = duration / 5;
    
    for (int i = 0; i <= 5; i++) {
      final timestamp = (i * step).round();
      final retention = 100.0 - (i * 5);
      points.add(RetentionPoint(
        timestamp: timestamp,
        retention: retention > 0 ? retention : 0,
        isDropOff: i > 0 && i % 2 == 0,
      ));
    }
    
    return points;
  }

  // Вычисление вирусного счета на основе базовых метрик
  double _calculateViralScore(ReelVideo reel) {
    final views = reel.viewCount ?? 0;
    final likes = reel.likeCount ?? 0;
    final comments = reel.commentCount ?? 0;
    final shares = reel.repostCount ?? 0;

    if (views == 0) return 0.0;

    // Простая формула на основе engagement rate
    final engagementRate = ((likes + comments * 2 + shares * 3) / views) * 100;
    
    // Нормализуем до 0-100
    final score = engagementRate * 10;
    return score > 100 ? 100.0 : (score < 0 ? 0.0 : score);
  }

  // Вычисление retention rate на основе базовых метрик
  double _calculateRetentionRate(ReelVideo reel) {
    final viralScore = _calculateViralScore(reel);
    // Retention обычно коррелирует с viral score
    return viralScore * 0.85;
  }

  // Генерация базовых эмоциональных триггеров
  List<EmotionalTrigger> _generateBasicEmotionalTriggers(double duration) {
    return [
      EmotionalTrigger(type: 'curiosity', intensity: 0.7, timestamp: (duration * 0.1).round()),
      EmotionalTrigger(type: 'excitement', intensity: 0.8, timestamp: (duration * 0.5).round()),
      EmotionalTrigger(type: 'surprise', intensity: 0.6, timestamp: (duration * 0.8).round()),
    ];
  }

  // Генерация базовых рекомендаций
  List<String> _generateBasicRecommendations(ReelVideo reel) {
    final recommendations = <String>[];
    
    final engagementRate = reel.viewCount != null && reel.viewCount! > 0
        ? ((reel.likeCount ?? 0) / reel.viewCount!) * 100
        : 0.0;
    
    if (engagementRate < 2) {
      recommendations.add('Низкий engagement rate. Попробуйте улучшить начало видео.');
    }
    
    if ((reel.commentCount ?? 0) < 10) {
      recommendations.add('Добавьте призыв к действию для увеличения комментариев.');
    }
    
    if (reel.caption == null || reel.caption!.isEmpty) {
      recommendations.add('Добавьте caption для лучшего понимания контента.');
    }
    
    return recommendations;
  }
}

