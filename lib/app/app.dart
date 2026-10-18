import 'package:flutter/material.dart';

import '../core/storage/token_storage.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/screens/link_device_screen.dart';
import '../features/sos/presentation/screens/home_screen.dart';

class RaceDayApp extends StatefulWidget {
  const RaceDayApp({super.key});

  @override
  State<RaceDayApp> createState() => _RaceDayAppState();
}

class _RaceDayAppState extends State<RaceDayApp> {
  late Future<bool> _session;

  @override
  void initState() {
    super.initState();
    _session = TokenStorage().readAccessToken().then(
      (token) => token != null && token.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RaceDay SOS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: FutureBuilder<bool>(
        future: _session,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!
              ? const HomeScreen()
              : LinkDeviceScreen(
                  onLinked: () => setState(() => _session = Future.value(true)),
                );
        },
      ),
    );
  }
}
