import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _key = 'jwt';
  final _storage = const FlutterSecureStorage();
  String? _fallbackToken;

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key) ?? _fallbackToken;
    } catch (_) {
      return _fallbackToken;
    }
  }

  Future<void> save(String token) async {
    _fallbackToken = token;
    try {
      await _storage.write(key: _key, value: token);
    } catch (_) {
      // Sur Web HTTP non-localhost (ex. 192.168.x.x), crypto.subtle est indisponible.
    }
  }

  Future<void> clear() async {
    _fallbackToken = null;
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
