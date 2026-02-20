import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

class Logger {
  static const String _name = 'TailscaleGUI';
  static LogLevel _currentLevel = LogLevel.debug;
  
  static void setLogLevel(LogLevel level) {
    _currentLevel = level;
    info('Log level set to: $level');
  }
  
  static void _log(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) {
    if (level.index < _currentLevel.index) return;
    
    final timestamp = DateTime.now().toIso8601String();
    final levelStr = level.toString().split('.').last.toUpperCase();
    final logMessage = '[$timestamp] [$levelStr] $_name: $message';
    
    // 输出到终端
    print(logMessage);
    
    // 如果有错误，也输出错误信息
    if (error != null) {
      print('ERROR DETAILS: $error');
    }
    
    // 如果有堆栈跟踪，也输出
    if (stackTrace != null) {
      print('STACK TRACE:\n$stackTrace');
    }
    
    // 同时输出到 Dart 开发者日志
    developer.log(
      message,
      name: _name,
      level: level.index * 100,
      error: error,
      stackTrace: stackTrace,
    );
  }
  
  static void debug(String message) {
    _log(LogLevel.debug, message);
  }
  
  static void info(String message) {
    _log(LogLevel.info, message);
  }
  
  static void warning(String message, {Object? error}) {
    _log(LogLevel.warning, message, error: error);
  }
  
  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }
}
