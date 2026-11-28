import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

final dioProvider = Provider<Dio>((ref){
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept':'application/json'}
    )
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options,handler) {
        options.headers['Authorization'] = 'Bearer Access Token';
        handler.next(options);
      }
    )
  );

ref.onDispose(dio.close);
return dio;
});