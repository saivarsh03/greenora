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
}

String _initialsFrom(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return name.trim().isEmpty ? 'G' : name.trim()[0].toUpperCase();
}
