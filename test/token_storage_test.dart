import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';

class _BrokenStorage extends FlutterSecureStorage {
  const _BrokenStorage();
  @override
  dynamic noSuchMethod(Invocation invocation) => throw Exception('broken');
  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) =>
      throw Exception('broken');
}

Future<(SharedPreferencesManager, SharedPreferences)> open(
    {FlutterSecureStorage? storage}) async {
  final prefs = await SharedPreferences.getInstance();
  final manager =
      SharedPreferencesManager(sharedPreferences: prefs, secureStorage: storage);
  await manager.loadToken();
  return (manager, prefs);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('moves the old token and deletes the saved password', () async {
    SharedPreferences.setMockInitialValues(
        {'token': 'old', 'uid': '7', 'saved_password': 'secret'});
    FlutterSecureStorage.setMockInitialValues({});
    final (manager, prefs) = await open();
    expect(manager.getString('token'), 'old');
    expect(manager.hasOwnerSession(), isTrue);
    expect(prefs.containsKey('token'), isFalse);
    expect(prefs.containsKey('saved_password'), isFalse);
    // Next start.
    final (again, _) = await open();
    expect(again.getString('token'), 'old');
  });

  test('a new token can be read at once and is gone after logout', () async {
    SharedPreferences.setMockInitialValues({'uid': '7'});
    FlutterSecureStorage.setMockInitialValues({});
    final (manager, prefs) = await open();
    final saving = manager.putString('token', 'new');
    expect(manager.getString('token'), 'new');
    await saving;
    expect(prefs.containsKey('token'), isFalse);
    await manager.clearKey('token');
    expect(manager.getString('token'), isNull);
    final (again, _) = await open();
    expect(again.getString('token'), isNull);
  });

  test('stays logged in when secure storage is broken', () async {
    SharedPreferences.setMockInitialValues({'token': 'old', 'uid': '7'});
    final (manager, prefs) = await open(storage: const _BrokenStorage());
    expect(manager.getString('token'), 'old');
    expect(prefs.getString('token'), 'old');
  });

  test('ignores a token left in the iOS Keychain by an old install', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'stale'});
    final (manager, _) = await open();
    expect(manager.getString('token'), isNull);
  });
}
