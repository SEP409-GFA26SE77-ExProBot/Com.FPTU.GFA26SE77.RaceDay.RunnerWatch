import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/device_id_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/device_code.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRemoteDataSource dataSource,
    required DeviceIdStorage deviceIdStorage,
    required TokenStorage tokenStorage,
  }) : _dataSource = dataSource,
       _deviceIdStorage = deviceIdStorage,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _dataSource;
  final DeviceIdStorage _deviceIdStorage;
  final TokenStorage _tokenStorage;
  Timer? _timer;
  DeviceCode? code;
  int secondsRemaining = 0;
  String? errorMessage;
  bool loading = true;
  bool linked = false;

  Future<void> start() async => requestCode();

  Future<void> requestCode() async {
    _timer?.cancel();
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final deviceId = await _deviceIdStorage.getOrCreate();
      code = await _dataSource.requestCode(deviceId);
      secondsRemaining = code!.expiresIn;
      loading = false;
      notifyListeners();
      _startCountdown();
    } on DioException catch (error) {
      loading = false;
      errorMessage = _networkMessage(error);
      notifyListeners();
    } catch (_) {
      loading = false;
      errorMessage = 'Phản hồi máy chủ không hợp lệ.';
      notifyListeners();
    }
  }

  String _networkMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối máy chủ. Kiểm tra API_BASE_URL và mạng.';
    }
    final status = error.response?.statusCode;
    return status == null
        ? 'Không thể kết nối máy chủ. Vui lòng thử lại.'
        : 'Máy chủ trả về lỗi HTTP $status.';
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsRemaining <= 1) {
        _timer?.cancel();
        unawaited(requestCode());
        return;
      }
      secondsRemaining--;
      notifyListeners();
    });
    unawaited(_poll());
  }

  Future<void> _poll() async {
    final current = code;
    if (current == null) return;
    await Future<void>.delayed(Duration(seconds: current.interval));
    if (_timer == null || code?.deviceCode != current.deviceCode) return;
    try {
      final token = await _dataSource.pollToken(current.deviceCode);
      await _tokenStorage.save(
        accessToken: token.accessToken,
        refreshToken: token.refreshToken,
      );
      linked = true;
      _timer?.cancel();
      notifyListeners();
    } on AuthPollException catch (error) {
      if (error.code == 'expired_token' ||
          error.code == 'invalid_grant' ||
          error.code == 'invalid_request') {
        await requestCode();
        return;
      }
      if (_timer != null) unawaited(_poll());
    } catch (_) {
      if (_timer != null) unawaited(_poll());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

AuthController createAuthController() {
  final client = ApiClient();
  return AuthController(
    dataSource: AuthRemoteDataSource(client),
    deviceIdStorage: DeviceIdStorage(),
    tokenStorage: TokenStorage(),
  );
}
