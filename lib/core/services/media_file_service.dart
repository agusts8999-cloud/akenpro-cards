import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class YoutubeMetadata {
  const YoutubeMetadata({
    required this.videoId,
    required this.title,
    this.channelName,
    this.thumbnailUrl,
  });

  final String videoId;
  final String title;
  final String? channelName;
  final String? thumbnailUrl;
}

class YoutubeMetadataService {
  static String? extractVideoId(String url) {
    final trimmed = url.trim();
    final patterns = [
      RegExp(r'youtu\.be/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/watch\?.*v=([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/embed/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com/shorts/([a-zA-Z0-9_-]{11})'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(trimmed);
      if (match != null) return match.group(1);
    }
    return null;
  }

  static String normalizeUrl(String url, String videoId) {
    return 'https://www.youtube.com/watch?v=$videoId';
  }

  static String embedUrl(String videoId) {
    return 'https://www.youtube.com/embed/$videoId?autoplay=1&rel=0';
  }

  static String thumbnailUrl(String videoId) {
    return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
  }

  Future<YoutubeMetadata> fetchMetadata(String url) async {
    final videoId = extractVideoId(url);
    if (videoId == null) {
      throw FormatException('URL YouTube tidak valid');
    }

    final normalized = normalizeUrl(url, videoId);
    final uri = Uri.parse(
      'https://www.youtube.com/oembed?url=${Uri.encodeComponent(normalized)}&format=json',
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return YoutubeMetadata(
          videoId: videoId,
          title: json['title'] as String? ?? 'Video YouTube',
          channelName: json['author_name'] as String?,
          thumbnailUrl: json['thumbnail_url'] as String? ?? thumbnailUrl(videoId),
        );
      }
    } catch (_) {}

    return YoutubeMetadata(
      videoId: videoId,
      title: 'Video YouTube',
      channelName: null,
      thumbnailUrl: thumbnailUrl(videoId),
    );
  }
}

class MediaFileService {
  Future<String> copyToMediaDir(String sourcePath, String mediaType) async {
    final appDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(p.join(appDir.path, 'media_library', mediaType));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(sourcePath)}';
    final destPath = p.join(mediaDir.path, fileName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
