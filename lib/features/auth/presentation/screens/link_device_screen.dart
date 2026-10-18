import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/auth_controller.dart';

class LinkDeviceScreen extends StatefulWidget {
  const LinkDeviceScreen({required this.onLinked, super.key});

  final VoidCallback onLinked;

  @override
  State<LinkDeviceScreen> createState() => _LinkDeviceScreenState();
}

class _LinkDeviceScreenState extends State<LinkDeviceScreen> {
  late final AuthController _controller;

  @override
  void initState() {
    super.initState();
    _controller = createAuthController()..addListener(_onChanged);
    _controller.start();
  }

  void _onChanged() {
    if (_controller.linked) widget.onLinked();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.code;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final safeWidth = constraints.maxWidth * 0.78;
            final contentWidth = safeWidth.clamp(220.0, 340.0);
            final qrSize = (constraints.maxWidth * 0.34).clamp(120.0, 150.0);

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'LIÊN KẾT ĐỒNG HỒ',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: constraints.maxWidth < 300 ? 18 : 22,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Mở app RaceDay trên điện thoại và quét mã',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      if (_controller.loading)
                        const CircularProgressIndicator(
                          color: AppColors.primary,
                        )
                      else if (code != null) ...[
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(8),
                          child: QrImageView(
                            data: code.verificationUrlComplete,
                            size: qrSize,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatCode(code.userCode),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'Mã hết hạn sau ${_controller.secondsRemaining}s',
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (_controller.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _controller.errorMessage!,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ],
                      TextButton(
                        onPressed: _controller.loading
                            ? null
                            : _controller.requestCode,
                        child: const Text('TẠO MÃ MỚI'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatCode(String value) {
    if (value.length <= 4) return value;
    return '${value.substring(0, 4)} ${value.substring(4)}';
  }
}
