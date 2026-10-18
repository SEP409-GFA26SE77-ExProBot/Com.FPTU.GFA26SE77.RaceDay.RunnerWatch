import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _holdTimer;
  Timer? _countdownTimer;
  double _progress = 0;
  bool _sending = false;
  int _countdown = 0;
  String _status = 'Sẵn sàng';

  void _startHold() {
    if (_sending) return;
    _progress = 0;
    _holdTimer?.cancel();
    _holdTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() {
        _progress += 0.05 / 3;
        if (_progress >= 1) {
          _holdTimer?.cancel();
          _beginCountdown();
        }
      });
    });
  }

  void _cancelHold() {
    if (_progress < 1 && _countdown == 0) {
      _holdTimer?.cancel();
      setState(() => _progress = 0);
    }
  }

  void _beginCountdown() {
    if (_countdown > 0) return;
    setState(() => _countdown = 5);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown <= 1) {
        timer.cancel();
        setState(() => _countdown = 0);
        unawaited(_sendSos());
        return;
      }
      setState(() => _countdown--);
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    setState(() {
      _countdown = 0;
      _progress = 0;
    });
  }

  Future<void> _sendSos() async {
    setState(() {
      _sending = true;
      _status = 'Đang lấy vị trí...';
    });
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      Position? position;
      if (permission != LocationPermission.denied &&
          permission != LocationPermission.deniedForever) {
        position = await Geolocator.getLastKnownPosition();
        position ??= await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
      }
      if (position == null) throw StateError('Không lấy được GPS');
      await ApiClient().post(
        ApiEndpoints.sos,
        authenticated: true,
        data: {
          'id': const Uuid().v4(),
          'lat': position.latitude,
          'lng': position.longitude,
          'accuracy': position.accuracy,
          'recordedAtUtc': DateTime.now().toUtc().toIso8601String(),
        },
      );
      setState(() => _status = 'Đã gửi, BTC đã nhận');
    } catch (_) {
      setState(() => _status = 'Không gửi được. Vui lòng thử lại.');
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.gps_fixed, color: AppColors.success),
              ),
            ),
            Expanded(
              child: Center(
                child: _countdown > 0
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_countdown',
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 72,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _cancelCountdown,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.surfaceBright,
                              minimumSize: const Size(140, 56),
                            ),
                            child: const Text('HỦY'),
                          ),
                        ],
                      )
                    : GestureDetector(
                        onLongPressStart: (_) => _startHold(),
                        onLongPressEnd: (_) => _cancelHold(),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 220,
                              height: 220,
                              child: CircularProgressIndicator(
                                value: _progress,
                                strokeWidth: 8,
                                color: AppColors.primary,
                                backgroundColor: AppColors.surfaceBright,
                              ),
                            ),
                            Container(
                              width: 185,
                              height: 185,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.danger,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _sending ? '...' : 'SOS',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            Text(_status, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            const Text('Giữ nút SOS trong 3 giây để kích hoạt'),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
