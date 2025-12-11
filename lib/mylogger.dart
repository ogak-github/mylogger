import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';

class MyAppLogger {
  static final MyAppLogger _instance = MyAppLogger._internal();

  factory MyAppLogger() {
    return _instance;
  }

  MyAppLogger get instance => _instance;

  MyAppLogger._internal() {
    // _sId = Uuid().v4();
  }

  late Logger _logger;
  // late String _sId;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _logger = Logger(
      //filter: ProductionFilter(),
      output: ConsoleOutput(),
      printer: ColoredLogPrinter(printTime: true),
      //AppLogFormat(colors: true, printTime: true),
    );
    _initialized = true;
  }

  Logger get logger => _logger;
  bool get initialize => _initialized;
}

class MyLogger {
  final String _prefix;
  final bool showInReleaseMode;
  MyLogger(this._prefix, {this.showInReleaseMode = false});

  MyLogger operator +(String prefix) {
    return MyLogger("$_prefix - $prefix");
  }

  void d(
    String message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kReleaseMode && !showInReleaseMode) return;
    MyAppLogger().logger.d(
      "$_prefix - $message",
      time: time,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void i(
    String message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kReleaseMode && !showInReleaseMode) return;
    MyAppLogger().logger.i(
      "$_prefix - $message",
      time: time,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void e(
    String message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kReleaseMode && !showInReleaseMode) return;
    MyAppLogger().logger.e(
      "$_prefix - $message",
      time: time,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void w(
    String message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kReleaseMode && !showInReleaseMode) return;
    MyAppLogger().logger.w(
      "$_prefix - $message",
      time: time,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

MyLogger createCustomLogger(String prefix) {
  return MyLogger(prefix);
}

String prettyPrintJson(dynamic input) {
  var encoder = const JsonEncoder.withIndent('  ');
  String prettyData = encoder.convert(input);
  return prettyData;
}

class AppLogFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    return true;
  }
}

class ColoredLogPrinter extends LogPrinter {
  static final levelColors = <Level, AnsiColor>{
    Level.trace: const AnsiColor.fg(14), // Use cyan-like color
    Level.debug: const AnsiColor.fg(13), // Use blue-like color
    Level.info: const AnsiColor.fg(10), // Use green-like color
    Level.warning: const AnsiColor.fg(11), // Use yellow-like color
    Level.error: const AnsiColor.fg(9), // Use red-like color
    Level.fatal: const AnsiColor.fg(15),
  };

  static final levelPrefixes = {
    Level.trace: '[TRACE]',
    Level.debug: '[DEBUG]',
    Level.info: '[INFO]',
    Level.warning: '[WARN]',
    Level.error: '[ERR]',
    Level.fatal: '[FATAL]',
  };

  final bool printTime;
  final bool colors;

  ColoredLogPrinter({this.printTime = false, this.colors = true});

  @override
  List<String> log(LogEvent event) {
    final messageStr = _stringifyMessage(event.message);
    final errorStr = event.error != null ? '  ERROR: ${event.error}' : '';
    final timeFormat = DateFormat("HH:mm:ss");
    final timeStr = printTime
        ? const AnsiColor.fg(15).call(timeFormat.format(event.time))
        : ''; // Use white color for times

    final output = [
      '${_labelFor(event.level)} $timeStr ${_msgColor(messageStr, event.level)}$errorStr',
    ];

    if (event.stackTrace != null) {
      output.add('STACK TRACE: ${event.stackTrace}');
    }
    return output;
  }

  String _msgColor(String message, Level level) {
    if (colors && levelColors.containsKey(level)) {
      return levelColors[level]!.call(message);
    }
    return message;
  }

  String _labelFor(Level level) {
    final prefix = levelPrefixes[level]!;
    if (colors && levelColors.containsKey(level)) {
      return levelColors[level]!.call(prefix);
    }
    return prefix;
  }

  String _stringifyMessage(dynamic message) {
    final finalMessage = message is Function ? message() : message;
    if (finalMessage is Map || finalMessage is Iterable) {
      const encoder = JsonEncoder.withIndent(null);
      return encoder.convert(finalMessage);
    } else {
      return finalMessage.toString();
    }
  }
}
