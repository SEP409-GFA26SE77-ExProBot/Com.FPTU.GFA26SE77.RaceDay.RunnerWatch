import 'package:uuid/uuid.dart';

import 'secure_storage.dart';

class DeviceIdStorage {
  DeviceIdStorage([SecureStorage? storage])
    : _storage = storage ?? const SecureStorage();

  static const _key = 'device_id';
  final SecureStorage _storage;

  Future<String> getOrCreate() async {
    final existing = await _storage.read(_key);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final id = const Uuid().v4();
    await _storage.write(_key, id);
    return id;
  }
}
