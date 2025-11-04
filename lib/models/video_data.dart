// Модель для ответа API getVideo
class VideoData {
  final String source;
  final ReelVideo reel;
  final InfluencerInfo? influencer;

  VideoData({
    required this.source,
    required this.reel,
    this.influencer,
  });

  factory VideoData.fromJson(Map<String, dynamic> json) {
    // reel_id может быть на верхнем уровне как 'id'
    final reelJson = json['reel'] ?? {};
    if (json['id'] != null && reelJson['reel_id'] == null) {
      reelJson['reel_id'] = json['id'].toString();
    }
    
    return VideoData(
      source: json['source'] ?? '',
      reel: ReelVideo.fromJson(reelJson),
      influencer: json['influencer_full_name'] != null ||
              json['influencer_username'] != null
          ? InfluencerInfo.fromJson(json)
          : null,
    );
  }
}

class ReelVideo {
  final int? influencerId;
  final String reelId;
  final String shortcode;
  final String? caption;
  final String? thumbnailUrl;
  final String? videoUrl;
  final String? transcription;
  final String? spritesheetUrl;
  final int? viewCount;
  final int? likeCount;
  final int? commentCount;
  final int? repostCount;
  final DateTime? postedAt;
  final double? videoDuration;
  final String? percentageDifference;
  final String? genAiDetection;
  final String? audioUrl;

  ReelVideo({
    this.influencerId,
    required this.reelId,
    required this.shortcode,
    this.caption,
    this.thumbnailUrl,
    this.videoUrl,
    this.transcription,
    this.spritesheetUrl,
    this.viewCount,
    this.likeCount,
    this.commentCount,
    this.repostCount,
    this.postedAt,
    this.videoDuration,
    this.percentageDifference,
    this.genAiDetection,
    this.audioUrl,
  });

  factory ReelVideo.fromJson(Map<String, dynamic> json) {
    return ReelVideo(
      influencerId: json['influencer_id'],
      reelId: json['reel_id'] ?? '',
      shortcode: json['shortcode'] ?? '',
      caption: json['caption'],
      thumbnailUrl: json['thumbnail_url'],
      videoUrl: json['video_url'],
      transcription: json['transcription'],
      spritesheetUrl: json['spritesheet_url'],
      viewCount: json['view_count'],
      likeCount: json['like_count'],
      commentCount: json['comment_count'],
      repostCount: json['repost_count'],
      postedAt: json['posted_at'] != null
          ? DateTime.parse(json['posted_at'])
          : null,
      videoDuration: json['video_duration']?.toDouble(),
      percentageDifference: json['percentage_difference']?.toString(),
      genAiDetection: json['gen_ai_detection'],
      audioUrl: json['audio_url'],
    );
  }
}

class InfluencerInfo {
  final String fullName;
  final String username;
  final String? image;

  InfluencerInfo({
    required this.fullName,
    required this.username,
    this.image,
  });

  factory InfluencerInfo.fromJson(Map<String, dynamic> json) {
    return InfluencerInfo(
      fullName: json['influencer_full_name'] ?? '',
      username: json['influencer_username'] ?? '',
      image: json['influencer_image'],
    );
  }
}

