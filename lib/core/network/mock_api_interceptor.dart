import 'dart:math';

import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// A fake backend that lives inside Dio.
///
/// It intercepts requests, answers them from memory and never touches the
/// network. The app code (repository, providers, UI) is identical to what it
/// would be with a real server – only this interceptor is removed.
///
/// Endpoints:
///   GET    /reels?page=1&limit=5
///   POST   /reels/{id}/like        DELETE /reels/{id}/like
///   POST   /reels/{id}/save        DELETE /reels/{id}/save
///   GET    /reels/{id}/comments
///   POST   /reels/{id}/comments    body: {"text": "..."}
class MockApiInterceptor extends Interceptor {
  static const _totalPages = 5;

  static const _videos = [
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ];

  static const _users = [
    'travel_with_ria',
    'chef.arjun',
    'fit_by_neha',
    'code.with.sam',
    'nature_nook',
    'street_snaps',
  ];

  static const _captions = [
    'Weekend vibes ✨ #reels',
    'Try this quick recipe tonight 🍝',
    'Day 12 of the 30-day challenge 💪',
    'One Flutter tip a day 💙',
    'Golden hour never gets old 🌅',
    'Caught this on my walk 📸',
  ];

  final _random = Random();

  // In-memory "database" ----------------------------------------------------
  final Map<String, bool> _liked = {};
  final Map<String, bool> _saved = {};
  final Map<String, List<Map<String, dynamic>>> _comments = {};

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Pretend the network is slow.
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final method = options.method.toUpperCase();
    final path = options.path;

    // Randomly fail write calls (for demonstrating rollback).
    final isWrite = method != 'GET';
    if (isWrite && _random.nextDouble() < AppConfig.mockFailureRate) {
      return _fail(options, handler, 500);
    }

    // GET /reels ------------------------------------------------------------
    if (method == 'GET' && path == '/reels') {
      final page = int.tryParse('${options.queryParameters['page']}') ?? 1;
      final limit = int.tryParse('${options.queryParameters['limit']}') ?? 5;
      return _ok(options, handler, _feedPage(page, limit));
    }

    final reelRoute = RegExp(r'^/reels/([^/]+)/(like|save|comments)$');
    final match = reelRoute.firstMatch(path);
    if (match == null) return _fail(options, handler, 404);

    final id = match.group(1)!;
    final action = match.group(2)!;

    switch ((method, action)) {
      case ('POST', 'like'):
        _liked[id] = true;
        return _ok(options, handler, {'ok': true});
      case ('DELETE', 'like'):
        _liked[id] = false;
        return _ok(options, handler, {'ok': true});
      case ('POST', 'save'):
        _saved[id] = true;
        return _ok(options, handler, {'ok': true});
      case ('DELETE', 'save'):
        _saved[id] = false;
        return _ok(options, handler, {'ok': true});
      case ('GET', 'comments'):
        return _ok(options, handler, {'data': _commentsFor(id)});
      case ('POST', 'comments'):
        final body = options.data as Map<String, dynamic>;
        final comment = {
          'id': 'c_${DateTime.now().microsecondsSinceEpoch}',
          'username': 'you',
          'text': body['text'],
          'createdAt': DateTime.now().toIso8601String(),
        };
        _commentsFor(id).insert(0, comment);
        return _ok(options, handler, comment, statusCode: 201);
      default:
        return _fail(options, handler, 405);
    }
  }

  // Helpers -----------------------------------------------------------------

  Map<String, dynamic> _feedPage(int page, int limit) {
    final items = List.generate(limit, (i) {
      final n = (page - 1) * limit + i; // global index of the reel
      final id = 'reel_$n';
      return {
        'id': id,
        'videoUrl': _videos[n % _videos.length],
        'username': _users[n % _users.length],
        'avatarUrl': 'https://i.pravatar.cc/150?img=${(n % 60) + 1}',
        'caption': _captions[n % _captions.length],
        'likesCount': 120 + (n * 977) % 48000,
        'commentsCount': _commentsFor(id).length,
        'isLiked': _liked[id] ?? false,
        'isSaved': _saved[id] ?? false,
      };
    });
    return {'data': items, 'page': page, 'hasMore': page < _totalPages};
  }

  List<Map<String, dynamic>> _commentsFor(String reelId) {
    return _comments.putIfAbsent(reelId, () {
      final seed = reelId.hashCode.abs() % 4; // 0..3 starter comments
      final now = DateTime.now();
      return List.generate(seed, (i) {
        return {
          'id': 'seed_${reelId}_$i',
          'username': _users[(i + seed) % _users.length],
          'text': ['Love this! 😍', 'Where was this shot?', 'Wow 🔥', 'Saved!'][i % 4],
          'createdAt': now.subtract(Duration(hours: i + 1)).toIso8601String(),
        };
      });
    });
  }

  void _ok(
    RequestOptions options,
    RequestInterceptorHandler handler,
    Object data, {
    int statusCode = 200,
  }) {
    handler.resolve(
      Response(requestOptions: options, statusCode: statusCode, data: data),
    );
  }

  void _fail(
    RequestOptions options,
    RequestInterceptorHandler handler,
    int statusCode,
  ) {
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: options, statusCode: statusCode),
      ),
    );
  }
}