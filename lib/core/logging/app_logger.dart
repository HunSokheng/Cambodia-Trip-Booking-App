import 'dart:convert';
import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

/// Structured logger with automatic redaction of personal data.
///
/// Usage: `AppLogger.info('booking.created', {'tripId': id})`.
/// Values whose key looks sensitive (email, phone, name, token...) are
/// replaced with `***`, so call sites cannot leak PII by accident.
abstract final class AppLogger {
  /// Minimum level that is emitted. Raise to [LogLevel.warning] in release.
  static LogLevel minLevel = LogLevel.debug;

  /// Optional sink (e.g. a crash reporter). Receives redacted records only.
  static void Function(Map<String, Object?> record)? sink;

  static const _sensitive = [
    'email',
    'phone',
    'name',
    'password',
    'token',
    'authorization',
    'secret',
    'card',
    'address',
  ];

  static void debug(String event, [Map<String, Object?>? data]) =>
      _log(LogLevel.debug, event, data);
  static void info(String event, [Map<String, Object?>? data]) =>
      _log(LogLevel.info, event, data);
  static void warning(String event, [Map<String, Object?>? data]) =>
      _log(LogLevel.warning, event, data);
  static void error(
    String event, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? data,
  }) => _log(LogLevel.error, event, {
    ...?data,
    if (error != null) 'errorType': error.runtimeType.toString(),
  }, stackTrace);

  /// Returns a copy of [data] with sensitive values masked (recursively).
  static Map<String, Object?> redact(Map<String, Object?> data) => {
    for (final e in data.entries)
      e.key: _isSensitive(e.key)
          ? '***'
          : e.value is Map<String, Object?>
          ? redact(e.value! as Map<String, Object?>)
          : e.value,
  };

  static bool _isSensitive(String key) {
    final k = key.toLowerCase();
    return _sensitive.any(k.contains);
  }

  static void _log(
    LogLevel level,
    String event,
    Map<String, Object?>? data, [
    StackTrace? stackTrace,
  ]) {
    if (level.index < minLevel.index) return;
    final record = <String, Object?>{
      'level': level.name,
      'event': event,
      'time': DateTime.now().toUtc().toIso8601String(),
      if (data != null) 'data': redact(data),
    };
    developer.log(
      jsonEncode(record),
      name: 'cambodia_trip',
      level: switch (level) {
        LogLevel.debug => 500,
        LogLevel.info => 800,
        LogLevel.warning => 900,
        LogLevel.error => 1000,
      },
      stackTrace: stackTrace,
    );
    sink?.call(record);
  }
}
