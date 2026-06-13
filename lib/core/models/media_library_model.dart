class MediaLibraryModel {
  const MediaLibraryModel({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.mediaType,
    this.filePath,
    this.youtubeUrl,
    this.youtubeVideoId,
    this.channelName,
    this.thumbnail,
    this.duration = 0,
    this.playbackPosition = 0,
    this.isFavorite = false,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String? description;
  final String category;
  final String mediaType;
  final String? filePath;
  final String? youtubeUrl;
  final String? youtubeVideoId;
  final String? channelName;
  final String? thumbnail;
  final int duration;
  final int playbackPosition;
  final bool isFavorite;
  final DateTime createdAt;

  factory MediaLibraryModel.fromMap(Map<String, dynamic> map) {
    return MediaLibraryModel(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String,
      mediaType: map['media_type'] as String,
      filePath: map['file_path'] as String?,
      youtubeUrl: map['youtube_url'] as String?,
      youtubeVideoId: map['youtube_video_id'] as String?,
      channelName: map['channel_name'] as String?,
      thumbnail: map['thumbnail'] as String?,
      duration: map['duration'] as int? ?? 0,
      playbackPosition: map['playback_position'] as int? ?? 0,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'media_type': mediaType,
        'file_path': filePath,
        'youtube_url': youtubeUrl,
        'youtube_video_id': youtubeVideoId,
        'channel_name': channelName,
        'thumbnail': thumbnail,
        'duration': duration,
        'playback_position': playbackPosition,
        'is_favorite': isFavorite ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  MediaLibraryModel copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? mediaType,
    String? filePath,
    String? youtubeUrl,
    String? youtubeVideoId,
    String? channelName,
    String? thumbnail,
    int? duration,
    int? playbackPosition,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return MediaLibraryModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      mediaType: mediaType ?? this.mediaType,
      filePath: filePath ?? this.filePath,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      youtubeVideoId: youtubeVideoId ?? this.youtubeVideoId,
      channelName: channelName ?? this.channelName,
      thumbnail: thumbnail ?? this.thumbnail,
      duration: duration ?? this.duration,
      playbackPosition: playbackPosition ?? this.playbackPosition,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
