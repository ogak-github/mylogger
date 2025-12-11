import 'package:flutter_test/flutter_test.dart';
import 'package:mylogger/mylogger.dart';

void main() {
  // Setup: run init before all tests
  setUpAll(() async {
    await MyAppLogger().init();
  });

  group('AppLogger', () {
    test('should be singleton', () {
      final logger1 = MyAppLogger();
      final logger2 = MyAppLogger();
      expect(identical(logger1, logger2), true);
    });

    test('should be initialized after init()', () async {
      expect(MyAppLogger().initialize, true);
    });
  });

  group('MyLogger', () {
    test('should create logger with prefix', () {
      final logger = MyLogger("TestPrefix");
      expect(logger, isA<MyLogger>());
    });

    test('should concatenate prefix with + operator', () {
      final logger = MyLogger("Module") + "SubModule";
      expect(logger, isA<MyLogger>());
      // Logger sekarang punya prefix "Module - SubModule"
    });

    test('should not throw when calling log methods', () {
      final logger = MyLogger("Test");

      // Test semua method tidak throw exception
      expect(() => logger.d("debug message"), returnsNormally);
      expect(() => logger.i("info message"), returnsNormally);
      expect(() => logger.w("warning message"), returnsNormally);
      expect(() => logger.e("error message"), returnsNormally);
    });

    test('should handle error and stackTrace parameters', () {
      final logger = MyLogger("Test");
      final error = Exception("Test error");
      final stackTrace = StackTrace.current;

      expect(
        () => logger.e(
          "error with details",
          error: error,
          stackTrace: stackTrace,
        ),
        returnsNormally,
      );
    });
  });

  group('createCustomLogger', () {
    test('should create MyLogger instance', () {
      final logger = createCustomLogger("Custom");
      expect(logger, isA<MyLogger>());
    });
  });

  group('prettyPrintJson', () {
    test('should format map to pretty JSON', () {
      final result = prettyPrintJson({"name": "test", "value": 123});
      expect(result, contains('"name"'));
      expect(result, contains('"test"'));
    });

    test('should format list to pretty JSON', () {
      final result = prettyPrintJson([1, 2, 3]);
      // Output is pretty-printed with indentation
      expect(result, contains('1'));
      expect(result, contains('2'));
      expect(result, contains('3'));
    });
  });
}
