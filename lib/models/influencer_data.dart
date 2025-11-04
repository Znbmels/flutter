// Модели данных для API ответа от rekreate.ai

class InfluencerData {
  final Influencer influencer;
  final List<Reel> reels;
  final Counts counts;

  InfluencerData({
    required this.influencer,
    required this.reels,
    required this.counts,
  });

  factory InfluencerData.fromJson(Map<String, dynamic> json) {
    return InfluencerData(
      influencer: Influencer.fromJson(json['influencer']),
      reels: (json['reels'] as List<dynamic>?)
              ?.map((reel) => Reel.fromJson(reel))
              .toList() ??
          [],
      counts: Counts.fromJson(json['counts'] ?? {}),
    );
  }
}

class Influencer {
  final int id;
  final int sourceId;
  final String? sourceUrl;
  final String? image;
  final String? description;
  final String? location;
  final List<String> locations;
  final String username;
  final String? fullName;
  final String? category;
  final int? tierId;
  final DateTime? lastUpdated;
  final DateTime? createdAt;

  Influencer({
    required this.id,
    required this.sourceId,
    this.sourceUrl,
    this.image,
    this.description,
    this.location,
    this.locations = const [],
    required this.username,
    this.fullName,
    this.category,
    this.tierId,
    this.lastUpdated,
    this.createdAt,
  });

  factory Influencer.fromJson(Map<String, dynamic> json) {
    return Influencer(
      id: json['id'] ?? 0,
      sourceId: json['source_id'] ?? 0,
      sourceUrl: json['source_url'],
      image: json['image'],
      description: json['description'],
      location: json['location'],
      locations: (json['locations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      username: json['username'] ?? '',
      fullName: json['full_name'],
      category: json['category'],
      tierId: json['tier_id'],
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}

class Reel {
  final int id;
  final int influencerId;
  final String reelId;
  final String shortcode;
  final String? caption;
  final String? thumbnailUrl;
  final String? videoUrl;
  final String? spritesheetUrl;
  final String? transcription;
  final int? viewCount;
  final double? percentageDifference;
  final int? likeCount;
  final int? commentCount;
  final DateTime? postedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? genAiDetection;
  final double? videoDuration;
  final int? repostCount;
  final String? language;

  Reel({
    required this.id,
    required this.influencerId,
    required this.reelId,
    required this.shortcode,
    this.caption,
    this.thumbnailUrl,
    this.videoUrl,
    this.spritesheetUrl,
    this.transcription,
    this.viewCount,
    this.percentageDifference,
    this.likeCount,
    this.commentCount,
    this.postedAt,
    this.createdAt,
    this.updatedAt,
    this.genAiDetection,
    this.videoDuration,
    this.repostCount,
    this.language,
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    return Reel(
      id: json['id'] ?? 0,
      influencerId: json['influencer_id'] ?? 0,
      reelId: json['reel_id'] ?? '',
      shortcode: json['shortcode'] ?? '',
      caption: json['caption'],
      thumbnailUrl: json['thumbnail_url'],
      videoUrl: json['video_url'],
      spritesheetUrl: json['spritesheet_url'],
      transcription: json['transcription'],
      viewCount: json['view_count'],
      percentageDifference: json['percentage_difference']?.toDouble(),
      likeCount: json['like_count'],
      commentCount: json['comment_count'],
      postedAt: json['posted_at'] != null
          ? DateTime.parse(json['posted_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      genAiDetection: json['gen_ai_detection'],
      videoDuration: json['video_duration']?.toDouble(),
      repostCount: json['repost_count'],
      language: json['language'],
    );
  }
}

class Counts {
  final int reelsTotal;
  final int captionsUnique;

  Counts({
    required this.reelsTotal,
    required this.captionsUnique,
  });

  factory Counts.fromJson(Map<String, dynamic> json) {
    return Counts(
      reelsTotal: json['reels_total'] ?? 0,
      captionsUnique: json['captions_unique'] ?? 0,
    );
  }
}

