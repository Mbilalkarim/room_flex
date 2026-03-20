import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// this will show formatted debug statement s
void debug(
  dynamic message, [
  dynamic error,
  StackTrace? stackTrace,
]) {
  if (kDebugMode) {
    Logger(
      printer: PrettyPrinter(),
    ).i(message);
  }
}

void debugError(
  dynamic message, [
  dynamic error,
  StackTrace? stackTrace,
]) {
  try {
    Logger().e(message);
  } catch (e) {
    debugPrintStack(stackTrace: stackTrace);
  }
}
