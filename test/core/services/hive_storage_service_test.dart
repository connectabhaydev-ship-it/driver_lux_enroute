import 'dart:io';

import 'package:driver_lux_enroute/core/global/global.dart';
import 'package:driver_lux_enroute/core/services/storage_service/storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/in_memory_hydrated_storage.dart';

void main() {
  late Directory dir;
  late InMemoryHydratedStorage cache;
  late BaseStorageService storage;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
    FlutterSecureStorage.setMockInitialValues({});
    cache = InMemoryHydratedStorage();
    storage = await HiveStorageService(cacheStorage: cache).init();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('local values round-trip through Hive and survive reopening', () async {
    await storage.setString('name', 'Lux');
    await storage.setBool('onboarded', value: true);
    await storage.setInt('count', 3);
    await storage.setDouble('ratio', 1.5);
    await storage.setStringList('tags', ['a', 'b']);

    await Hive.close();
    final reopened = await HiveStorageService(cacheStorage: cache).init();
    expect(reopened.getString('name'), 'Lux');
    expect(reopened.getBool('onboarded'), isTrue);
    expect(reopened.getInt('count'), 3);
    expect(reopened.getDouble('ratio'), 1.5);
    expect(reopened.getStringList('tags'), ['a', 'b']);
    expect(reopened.getString('missing'), isNull);
  });

  test('secure values use flutter_secure_storage', () async {
    await storage.setSecureString('token', 'abc');
    expect(await storage.getSecureString('token'), 'abc');
  });

  test(
    'clearUserData wipes tokens and screen cache but keeps device preferences',
    () async {
      await storage.setBool('onboarded', value: true);
      await storage.setSecureString('token', 'abc');
      await cache.write('BookingListBloc', {'items': <Object>[]});

      final preferences = InMemoryHydratedStorage();
      final theme = ThemeCubit(storage: preferences)
        ..updateTheme(ThemeMode.dark);
      await Future<void>.delayed(Duration.zero);

      await storage.clearUserData();

      expect(await storage.getSecureString('token'), isNull);
      expect(cache.values, isEmpty);
      expect(storage.getBool('onboarded'), isTrue);
      expect(ThemeCubit(storage: preferences).state, ThemeMode.dark);
      await theme.close();
    },
  );

  test('clearAll wipes everything', () async {
    await storage.setBool('onboarded', value: true);
    await cache.write('x', 1);
    await storage.clearAll();
    expect(storage.getBool('onboarded'), isNull);
    expect(cache.values, isEmpty);
  });
}
