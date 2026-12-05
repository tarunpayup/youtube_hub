import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import 'models/comment.dart';
import 'models/reel.dart';

/// The only class that knows about URLs and Dio.
/// Everything above it (notifiers, widgets) works with plain Dart objects.
class ReelsRepository {
  ReelsRepository(this._dio);

  final Dio _dio;

  Future<ReelsPage> fetchReels({required int page, int limit = 5}) {
    return _guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/reels',
        queryParameters: {'page': page, 'limit': limit},
      );
      return ReelsPage.fromJson(res.data!);
    });
  }

  /// POST to like, DELETE to un-like.
  Future<void> setLike(String reelId, bool liked) {
    return _guard(() async {
      final path = '/reels/$reelId/like';
      if (liked) {
        await _dio.post<void>(path);
      } else {
        await _dio.delete<void>(path);
      }
    });
  }

  Future<void> setSaved(String reelId, bool saved) {
    return _guard(() async {
      final path = '/reels/$reelId/save';
      if (saved) {
        await _dio.post<void>(path);
      } else {
        await _dio.delete<void>(path);
      }
    });
  }

  Future<List<Comment>> fetchComments(String reelId) {
    return _guard(() async {
      final res =
          await _dio.get<Map<String, dynamic>>('/reels/$reelId/comments');
      return (res.data!['data'] as List)
          .map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<Comment> addComment(String reelId, String text) {
    return _guard(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/reels/$reelId/comments',
        data: {'text': text},
      );
      return Comment.fromJson(res.data!);
    });
  }

  /// Converts DioException -> ApiException in one place.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

final reelsRepositoryProvider = Provider<ReelsRepository>((ref) {
  return ReelsRepository(ref.watch(dioProvider));
});