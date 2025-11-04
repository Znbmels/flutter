// Сервис для работы с API поиска рилсов
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/reel_search_response.dart';

class ReelSearchService {
  static const String _searchBaseUrl = 'http://157.180.53.86:8108';
  static const String _searchEndpoint = '/collections/reels/documents/search';

  // Поиск рилсов по запросу
  Future<ReelSearchResponse?> searchReels(
    String query, {
    int limit = 10,
  }) async {
    if (query.trim().isEmpty) {
      return null;
    }

    try {
      final String fullUrl;
      final Map<String, String> headers;
      
      if (kIsWeb) {
        // Для веб используем альтернативный прокси или allorigins с API ключом в URL
        // Typesense API требует заголовок x-typesense-api-key, но CORS прокси не передают заголовки
        // Используем fallback метод через allorigins
        return await _searchReelsWithAllOrigins(query, limit);
      } else {
        final encodedQuery = Uri.encodeComponent(query);
        fullUrl =
            '$_searchBaseUrl$_searchEndpoint?q=$encodedQuery&query_by=caption,username,transcription&limit=$limit';
        
        headers = {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-typesense-api-key': 'xyz',
        };
      }

      final url = Uri.parse(fullUrl);
      final response = await http.get(
        url,
        headers: headers,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          return http.Response('', 408);
        },
      );

      if (response.statusCode == 200) {
        dynamic jsonData;
        if (kIsWeb) {
          // corsproxy.io возвращает данные напрямую, не обернутые
          try {
            jsonData = json.decode(response.body);
            // Если это ошибка от API (например, Forbidden), проверяем
            if (jsonData is Map && jsonData.containsKey('message')) {
              debugPrint('API Error: ${jsonData['message']}');
              // Пробуем альтернативный подход - используем allorigins но с API ключом в URL
              return await _searchReelsWithAllOrigins(query, limit);
            }
          } catch (e) {
            debugPrint('Ошибка парсинга ответа: $e');
            return null;
          }
        } else {
          jsonData = json.decode(response.body);
        }

        return ReelSearchResponse.fromJson(jsonData);
      } else {
        debugPrint('Ошибка поиска: ${response.statusCode} - ${response.body}');
        // Если corsproxy не работает, пробуем allorigins
        if (kIsWeb && response.statusCode != 200) {
          return await _searchReelsWithAllOrigins(query, limit);
        }
        return null;
      }
    } catch (e) {
      debugPrint('Ошибка при поиске рилсов: $e');
      // Пробуем альтернативный метод для веб
      if (kIsWeb) {
        return await _searchReelsWithAllOrigins(query, limit);
      }
      return null;
    }
  }

  // Альтернативный метод поиска через allorigins (для веб-версии)
  // ВАЖНО: Typesense API требует заголовок x-typesense-api-key, но CORS прокси не передают заголовки
  // Решение: использовать собственный backend прокси или настроить CORS на Typesense сервере
  Future<ReelSearchResponse?> _searchReelsWithAllOrigins(String query, int limit) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      
      // Пробуем несколько вариантов:
      // 1. С API ключом в URL (если API поддерживает)
      // 2. Без API ключа (если сервер не требует его для чтения)
      
      // Вариант 1: с API ключом в URL
      var searchUrl =
          '$_searchBaseUrl$_searchEndpoint?q=$encodedQuery&query_by=caption,username,transcription&limit=$limit&x-typesense-api-key=xyz';
      var encodedSearchUrl = Uri.encodeComponent(searchUrl);
      var fullUrl = 'https://api.allorigins.win/get?url=$encodedSearchUrl';

      var url = Uri.parse(fullUrl);
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          return http.Response('', 408);
        },
      );

      if (response.statusCode == 200) {
        final proxyResponse = json.decode(response.body);
        if (proxyResponse['contents'] != null) {
          final jsonData = json.decode(proxyResponse['contents']);
          // Проверяем на ошибки API
          if (jsonData is Map && jsonData.containsKey('message')) {
            debugPrint('API Error через allorigins (с ключом): ${jsonData['message']}');
            
            // Пробуем без API ключа (если сервер позволяет)
            return await _trySearchWithoutApiKey(query, limit);
          }
          return ReelSearchResponse.fromJson(jsonData);
        } else {
          debugPrint('Неверный формат ответа от allorigins прокси');
          return null;
        }
      }
      
      // Если не сработало, пробуем без API ключа
      return await _trySearchWithoutApiKey(query, limit);
    } catch (e) {
      debugPrint('Ошибка при поиске через allorigins: $e');
      return await _trySearchWithoutApiKey(query, limit);
    }
  }

  // Попытка поиска без API ключа (если сервер позволяет публичный доступ)
  Future<ReelSearchResponse?> _trySearchWithoutApiKey(String query, int limit) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final searchUrl =
          '$_searchBaseUrl$_searchEndpoint?q=$encodedQuery&query_by=caption,username,transcription&limit=$limit';
      final encodedSearchUrl = Uri.encodeComponent(searchUrl);
      final fullUrl = 'https://api.allorigins.win/get?url=$encodedSearchUrl';

      final url = Uri.parse(fullUrl);
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          return http.Response('', 408);
        },
      );

      if (response.statusCode == 200) {
        final proxyResponse = json.decode(response.body);
        if (proxyResponse['contents'] != null) {
          final jsonData = json.decode(proxyResponse['contents']);
          if (jsonData is Map && jsonData.containsKey('message')) {
            debugPrint('API Error без ключа: ${jsonData['message']}');
            debugPrint('ВНИМАНИЕ: Для работы поиска на веб нужен backend прокси, который добавляет заголовок x-typesense-api-key');
            return null;
          }
          return ReelSearchResponse.fromJson(jsonData);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Ошибка при поиске без API ключа: $e');
      return null;
    }
  }
}

