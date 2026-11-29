import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Local storage configuration constants.
abstract final class LocalStorage {
  /// Default Hive box name used by [LocalStorageService].
  static const String filename = 'storylua_storage';
}

/// Async key-value local storage service backed by Hive.
///
/// Every operation ensures the [LocalStorage.filename] box is opened before
/// reading or writing data.
class LocalStorageService {
  /// Initializes Hive for Flutter and opens [LocalStorage.filename].
  Future<void> init() async {
    await Hive.initFlutter();
    await _ensureBoxOpen();
  }

  Future<Box<dynamic>> _ensureBoxOpen() async {
    if (Hive.isBoxOpen(LocalStorage.filename)) {
      return Hive.box<dynamic>(LocalStorage.filename);
    }
    return Hive.openBox<dynamic>(LocalStorage.filename);
  }

  /// Stores [value] under [key].
  Future<void> add(String key, dynamic value) async {
    final Box<dynamic> box = await _ensureBoxOpen();
    await box.put(key, value);
  }

  /// Retrieves the value stored under [key], or [defaultValue] if absent.
  Future<dynamic> get(String key, {dynamic defaultValue}) async {
    final Box<dynamic> box = await _ensureBoxOpen();
    return box.get(key, defaultValue: defaultValue);
  }

  /// Returns `true` if [key] exists in storage.
  Future<bool> containsKey(String key) async {
    final Box<dynamic> box = await _ensureBoxOpen();
    return box.containsKey(key);
  }

  /// Deletes the entry for [key].
  Future<void> delete(String key) async {
    final Box<dynamic> box = await _ensureBoxOpen();
    await box.delete(key);
  }

  /// Clears all entries from [LocalStorage.filename] and returns the number of
  /// deleted entries.
  Future<int> clear() async {
    final Box<dynamic> box = await _ensureBoxOpen();
    return box.clear();
  }

  /// Returns all key-value pairs stored in [LocalStorage.filename].
  Future<Map<dynamic, dynamic>> getAll() async {
    final Box<dynamic> box = await _ensureBoxOpen();
    return box.toMap();
  }

  /// Closes the [LocalStorage.filename] box if it is currently open.
  Future<void> close() async {
    if (Hive.isBoxOpen(LocalStorage.filename)) {
      await Hive.box<dynamic>(LocalStorage.filename).close();
    }
  }
}

/// Riverpod provider for [LocalStorageService].
final Provider<LocalStorageService> localStorageServiceProvider =
    Provider<LocalStorageService>(
  (Ref ref) => LocalStorageService(),
);

final appStorage=LocalStorageService();
