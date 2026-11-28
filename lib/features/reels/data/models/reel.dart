/// Immutable data model for one reel.
///
/// Hand-written (no code generation) so students can see exactly what
/// fromJson / copyWith do.
class Reel {
  const Reel({
    required this.id,
    required this.videoUrl,
    required this.username,
    required this.avatarUrl,
    required this.caption,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.isSaved,
  });

  final String id;
  final String videoUrl;
  final String username;
  final String avatarUrl;
  final String caption;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final bool isSaved;

  factory Reel.fromJson(Map<String, dynamic> json) => Reel(
        id: json['id'] as String,
        videoUrl: json['videoUrl'] as String,
        username: json['username'] as String,
        avatarUrl: json['avatarUrl'] as String? ?? '',
        caption: json['caption'] as String? ?? '',
        likesCount: json['likesCount'] as int? ?? 0,
        commentsCount: json['commentsCount'] as int? ?? 0,
        isLiked: json['isLiked'] as bool? ?? false,
        isSaved: json['isSaved'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'videoUrl': videoUrl,
        'username': username,
        'avatarUrl': avatarUrl,
        'caption': caption,
        'likesCount': likesCount,
        'commentsCount': commentsCount,
        'isLiked': isLiked,
        'isSaved': isSaved,
      };

  Reel copyWith({
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    bool? isSaved,
  }) =>
      Reel(
        id: id,
        videoUrl: videoUrl,
        username: username,
        avatarUrl: avatarUrl,
        caption: caption,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount ?? this.commentsCount,
        isLiked: isLiked ?? this.isLiked,
        isSaved: isSaved ?? this.isSaved,
      );
}

class ReelsPage {
  const ReelsPage({required this.reels, required this.hasMore});

  final List<Reel> reels;
  final bool hasMore;

  factory ReelsPage.fromJson(Map<String, dynamic> json) => ReelsPage(
        reels: (json['data'] as List)
            .map((e) => Reel.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasMore: json['hasMore'] as bool? ?? false,
      );
}