import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/device_code.dart';
import '../models/token_response.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<DeviceCode> requestCode(String deviceId) async {
    final response = await _client.post(
      ApiEndpoints.authCode,
      data: {'deviceId': deviceId},
    );
    return DeviceCode.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TokenResponse> pollToken(String deviceCode) async {
    try {
      final response = await _client.post(
        ApiEndpoints.authToken,
        data: {
          'deviceCode': deviceCode,
          'grantType': 'urn:ietf:params:oauth:grant-type:device_code',
        },
      );
      return TokenResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      final data = error.response?.data;
      final code = data is Map<String, dynamic> ? data['error'] : null;
      throw AuthPollException(code?.toString() ?? 'network_error');
    }
  }
}

class AuthPollException implements Exception {
  const AuthPollException(this.code);

  final String code;
}
