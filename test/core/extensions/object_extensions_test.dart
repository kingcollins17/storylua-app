import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/extensions/object_extensions.dart';

class _EncodableSample {
  const _EncodableSample(this.name);

  final String name;

  Map<String, dynamic> toJson() => <String, dynamic>{'name': name};
}

class _NonEncodableSample {
  @override
  String toString() => 'NonEncodableSample';
}

void main() {
  setUp(() {
    DebugCache.instance.clear();
  });

  group('ObjectExtensions.formatJson', () {
    test('formats maps with indentation', () {
      final String formatted = <String, dynamic>{'a': 1, 'b': 'two'}.formatJson();
      expect(formatted, '{\n  "a": 1,\n  "b": "two"\n}');
    });

    test('formats objects with toJson()', () {
      const _EncodableSample sample = _EncodableSample('StoryLua');
      expect(sample.formatJson(), '{\n  "name": "StoryLua"\n}');
    });

    test('falls back to toString() for non-encodable objects', () {
      final _NonEncodableSample sample = _NonEncodableSample();
      expect(sample.formatJson(), 'NonEncodableSample');
    });

    test('formats null as "null"', () {
      const Object? value = null;
      expect(value.formatJson(), 'null');
    });
  });

  group('DebugCache and debugLog', () {
    test('DebugCache is a singleton and notifies listeners on add/clear', () {
      expect(identical(DebugCache(), DebugCache.instance), isTrue);

      int notifications = 0;
      void listener() => notifications++;

      DebugCache.instance.addListener(listener);
      addTearDown(() => DebugCache.instance.removeListener(listener));

      <String, dynamic>{'status': 'ok'}.debugLog(level: DebugLevel.network);
      expect(notifications, 1);
      expect(DebugCache.instance.cache, hasLength(1));
      expect(DebugCache.instance.cache.first.level, DebugLevel.network);
      expect(
        DebugCache.instance.cache.first.data,
        <String, dynamic>{'status': 'ok'},
      );

      DebugCache.instance.clear();
      expect(notifications, 2);
      expect(DebugCache.instance.cache, isEmpty);
    });
  });
}

