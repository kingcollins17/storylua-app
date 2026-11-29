import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:storylua/core/local_storage_service.dart';

void main() {
  late Directory tempDir;
  late LocalStorageService storage;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('storylua_hive_test_');
    Hive.init(tempDir.path);
    storage = LocalStorageService();
  });

  tearDown(() async {
    await storage.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('opens LocalStorage.filename and supports add, get, delete, clear', () async {
    expect(Hive.isBoxOpen(LocalStorage.filename), isFalse);

    await storage.add('token', 'abc123');
    expect(Hive.isBoxOpen(LocalStorage.filename), isTrue);
    expect(await storage.containsKey('token'), isTrue);
    expect(await storage.get('token'), 'abc123');

    await storage.add('theme', 'comic');
    expect(await storage.getAll(), <dynamic, dynamic>{
      'token': 'abc123',
      'theme': 'comic',
    });

    await storage.delete('token');
    expect(await storage.containsKey('token'), isFalse);
    expect(await storage.get('token'), isNull);

    final int cleared = await storage.clear();
    expect(cleared, 1);
    expect(await storage.getAll(), isEmpty);
  });
}

