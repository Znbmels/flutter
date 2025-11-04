// Модель для ответа API поиска рилсов
class ReelSearchResponse {
  final List<ReelSearchHit> hits;
  final int? limit;
  final int? offset;
  final int? estimatedTotalHits;
  final int? processingTimeMs;
  final String? query;

  ReelSearchResponse({
    required this.hits,
    this.limit,
    this.offset,
    this.estimatedTotalHits,
    this.processingTimeMs,
    this.query,
  });

  factory ReelSearchResponse.fromJson(Map<String, dynamic> json) {
    return ReelSearchResponse(
      hits: (json['hits'] as List<dynamic>?)
              ?.map((e) => ReelSearchHit.fromJson(e))
              .toList() ??
          [],
      limit: json['limit'],
      offset: json['offset'],
      estimatedTotalHits: json['estimatedTotalHits'],
      processingTimeMs: json['processingTimeMs'],
      query: json['query'],
    );
  }
}

class ReelSearchHit {
  final String shortcode;
  final String? caption;
  final String? username;
  final String? transcription;
  final Map<String, dynamic>? document;

  ReelSearchHit({
    required this.shortcode,
    this.caption,
    this.username,
    this.transcription,
    this.document,
  });

  factory ReelSearchHit.fromJson(Map<String, dynamic> json) {
    // shortcode может быть в document или на верхнем уровне
    final doc = json['document'] as Map<String, dynamic>? ?? json;
    return ReelSearchHit(
      shortcode: doc['shortcode'] ?? json['shortcode'] ?? '',
      caption: doc['caption'] ?? json['caption'],
      username: doc['username'] ?? json['username'],
      transcription: doc['transcription'] ?? json['transcription'],
      document: doc,
    );
  }
}

