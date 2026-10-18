import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient([TokenStorage? tokenStorage])
    : _tokenStorage = tokenStorage ?? TokenStorage(),
      dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: const {'Content-Type': 'application/json'},
        ),
      );

  final Dio dio;
  final TokenStorage _tokenStorage;

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    bool authenticated = false,
  }) async {
    final headers = <String, dynamic>{};
    if (authenticated) {
      final token = await _tokenStorage.readAccessToken();
      if (token == null) {
        throw StateError('Thiết bị chưa được liên kết');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return dio.post(
      path,
      data: data,
      options: Options(headers: headers),
    );
  }
}
