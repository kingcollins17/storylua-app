import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Log severity / category for [ObjectExtensions.debugLog] and [DebugCache].
enum DebugLevel {
  network,
  error,
  info,
}

/// A single debug log entry stored in [DebugCache].
class DebugData {
  const DebugData({
    required this.level,
    required this.data,
    required this.timestamp,
  });

  final DebugLevel level;
  final dynamic data;
  final DateTime timestamp;
}

/// Singleton in-memory debug log cache that notifies listeners on updates.
class DebugCache extends ChangeNotifier {
  DebugCache._();

  static final DebugCache instance = DebugCache._();

  factory DebugCache() => instance;

  final List<DebugData> _cache = <DebugData>[];

  /// Read-only view of cached debug entries.
  List<DebugData> get cache => List<DebugData>.unmodifiable(_cache);

  /// Adds a [DebugData] entry to the cache and notifies listeners.
  void add(DebugData item) {
    _cache.add(item);
    notifyListeners();
  }

  /// Clears all entries from the cache and notifies listeners.
  void clear() {
    _cache.clear();
    notifyListeners();
  }
}

/// Formatting and debug logging helpers for any [Object?].
extension ObjectExtensions on Object? {
  /// Formats this object as indented JSON when encodable (including objects
  /// with a `toJson` method), falling back to [toString] otherwise.
  String formatJson({String indent = '  '}) {
    if (this == null) {
      return 'null';
    }

    try {
      return JsonEncoder.withIndent(indent).convert(this);
    } catch (_) {
      return toString();
    }
  }

  /// Logs [formatJson] using `developer.log` and records the entry in
  /// [DebugCache].
  void debugLog({DebugLevel level = DebugLevel.info}) {
    final String formatted = formatJson();
    developer.log(
      formatted,
      name: level.name.toUpperCase(),
    );
    DebugCache.instance.add(
      DebugData(
        level: level,
        data: this,
        timestamp: DateTime.now(),
      ),
    );
  }
}

