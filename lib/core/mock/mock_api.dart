import 'dart:async';

class MockApiException implements Exception {
  const MockApiException(
    this.operation, [
    this.message = 'Mock operation failed',
  ]);

  final String operation;
  final String message;

  @override
  String toString() => 'MockApiException: $operation: $message';
}

class MockApi {
  MockApi({
    this.readDelay = const Duration(milliseconds: 350),
    this.writeDelay = const Duration(milliseconds: 650),
  });

  final Duration readDelay;
  final Duration writeDelay;
  final Map<String, int> _failures = {};

  void failNext(String operation) {
    _failures[operation] = (_failures[operation] ?? 0) + 1;
  }

  bool _consumeFailure(String operation) {
    final count = _failures[operation] ?? 0;
    if (count == 0) return false;
    if (count == 1) {
      _failures.remove(operation);
    } else {
      _failures[operation] = count - 1;
    }
    return true;
  }

  Future<T> read<T>(String operation, FutureOr<T> Function() action) async {
    if (readDelay != Duration.zero) await Future<void>.delayed(readDelay);
    if (_consumeFailure(operation)) {
      throw MockApiException(operation);
    }
    return action();
  }

  Future<T> write<T>(String operation, FutureOr<T> Function() action) async {
    if (writeDelay != Duration.zero) await Future<void>.delayed(writeDelay);
    if (_consumeFailure(operation)) {
      throw MockApiException(operation);
    }
    return action();
  }
}
