import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final hasSessionProvider = FutureProvider<bool>((ref) async {
  final token = await ref.watch(tokenStorageProvider).readAccessToken();
  return token != null && token.isNotEmpty;
});
