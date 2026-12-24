import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Classification for items displayed in the Greenora Community social feed.
enum CommunityPostType {
  post('Post', Icons.photo_camera_outlined),
  announcement('Announcement', Icons.campaign_outlined),
  experience('Experience', Icons.auto_stories_outlined);

  const CommunityPostType(this.label, this.icon);

  final String label;
  final IconData icon;

  static CommunityPostType fromName(String? raw) {
    for (final value in CommunityPostType.values) {
      if (value.name == raw) return value;
    }
    return CommunityPostType.post;
  }
}

/// Immutable comment attached to a [CommunityPost].
final class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.avatarColorValue,
    required this.body,
    required this.dateLabel,
    this.authorAvatarSource,
    this.isVerified = false,
  });

  final String id;
  final String authorName;
  final String authorRole;
  final int avatarColorValue;
  final String body;
  final String dateLabel;
  final String? authorAvatarSource;
  final bool isVerified;

  String get authorInitials => _initialsFrom(authorName);

  Map<String, Object?> toJson() => {
    'id': id,
    'authorName': authorName,
    'authorRole': authorRole,
    'avatarColorValue': avatarColorValue,
    'body': body,
    'dateLabel': dateLabel,
    'authorAvatarSource': authorAvatarSource,
    'isVerified': isVerified,
  };

  factory CommunityComment.fromJson(Map<String, Object?> json) {
    return CommunityComment(
      id: (json['id'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Member',
      authorRole: (json['authorRole'] as String?) ?? 'Greenora Member',
      avatarColorValue: (json['avatarColorValue'] as int?) ?? 0xFF1E4D35,
      body: (json['body'] as String?) ?? '',
      dateLabel: (json['dateLabel'] as String?) ?? 'Just now',
      authorAvatarSource: json['authorAvatarSource'] as String?,
      isVerified: (json['isVerified'] as bool?) ?? false,
    );
  }
}

/// Immutable social-feed entry supporting gardening posts, announcements,
/// and member experiences.
final class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.avatarColorValue,
    required this.gardenLocation,
    required this.type,
    required this.body,
    required this.dateLabel,
    required this.likeCount,
    required this.comments,
    this.authorAvatarSource,
    this.isVerified = false,
    this.title,
    this.imageAsset,
    this.imageBytes,
    this.imageName,
    this.tags = const [],
    this.isLiked = false,
    this.isBookmarked = false,
  });

  /// Maximum encoded image byte length persisted directly in key-value storage.
  static const int maxPersistedImageBytes = 1500000;

  final String id;
  final String authorName;
  final String authorRole;
  final int avatarColorValue;
  final String? authorAvatarSource;
  final bool isVerified;
  final String gardenLocation;
  final CommunityPostType type;
  final String? title;
  final String body;
  final String? imageAsset;
  final Uint8List? imageBytes;
  final String? imageName;
  final String dateLabel;
  final int likeCount;
  final List<CommunityComment> comments;
  final List<String> tags;
  final bool isLiked;
  final bool isBookmarked;

  String get authorInitials => _initialsFrom(authorName);

  bool get hasImage => imageBytes != null || imageAsset != null;

  int get commentCount => comments.length;

  CommunityPost copyWith({
    int? likeCount,
    List<CommunityComment>? comments,
    bool? isLiked,
    bool? isBookmarked,
  }) {
    return CommunityPost(
      id: id,
      authorName: authorName,
      authorRole: authorRole,
      avatarColorValue: avatarColorValue,
      authorAvatarSource: authorAvatarSource,
      isVerified: isVerified,
      gardenLocation: gardenLocation,
      type: type,
      title: title,
      body: body,
      imageAsset: imageAsset,
      imageBytes: imageBytes,
      imageName: imageName,
      dateLabel: dateLabel,
      likeCount: likeCount ?? this.likeCount,
      comments: comments ?? this.comments,
      tags: tags,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  Map<String, Object?> toJson() {
    final persistBytes =
        imageBytes != null && imageBytes!.length <= maxPersistedImageBytes
        ? base64Encode(imageBytes!)
        : null;

    return {
      'id': id,
      'authorName': authorName,
      'authorRole': authorRole,
      'avatarColorValue': avatarColorValue,
      'authorAvatarSource': authorAvatarSource,
      'isVerified': isVerified,
      'gardenLocation': gardenLocation,
      'type': type.name,
      'title': title,
      'body': body,
      'imageAsset': imageAsset,
      'imageBytesBase64': persistBytes,
      'imageName': imageName,
      'dateLabel': dateLabel,
      'likeCount': likeCount,
      'tags': tags,
      'comments': [for (final comment in comments) comment.toJson()],
    };
  }

  factory CommunityPost.fromJson(Map<String, Object?> json) {
    final rawBytes = json['imageBytesBase64'] as String?;
    Uint8List? decodedBytes;
    if (rawBytes != null && rawBytes.isNotEmpty) {
      try {
        decodedBytes = base64Decode(rawBytes);
      } catch (_) {
        decodedBytes = null;
      }
    }

    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.whereType<String>().toList()
        : const <String>[];

    final rawComments = json['comments'];
    final comments = rawComments is List
        ? rawComments
              .whereType<Map<String, Object?>>()
              .map(CommunityComment.fromJson)
              .toList()
        : const <CommunityComment>[];

    return CommunityPost(
      id: (json['id'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Greenora Member',
      authorRole: (json['authorRole'] as String?) ?? 'Eco Explorer',
      avatarColorValue: (json['avatarColorValue'] as int?) ?? 0xFF1E4D35,
      authorAvatarSource: json['authorAvatarSource'] as String?,
      isVerified: (json['isVerified'] as bool?) ?? false,
      gardenLocation:
          (json['gardenLocation'] as String?) ?? 'Your Neighborhood Garden',
      type: CommunityPostType.fromName(json['type'] as String?),
      title: json['title'] as String?,
      body: (json['body'] as String?) ?? '',
      imageAsset: json['imageAsset'] as String?,
      imageBytes: decodedBytes,
      imageName: json['imageName'] as String?,
      dateLabel: (json['dateLabel'] as String?) ?? 'Just now',
      likeCount: (json['likeCount'] as int?) ?? 0,
      tags: tags,
      comments: comments,
    );
  }
}

String _initialsFrom(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return name.trim().isEmpty ? 'G' : name.trim()[0].toUpperCase();
}
