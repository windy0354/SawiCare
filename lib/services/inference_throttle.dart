class InferenceThrottle {
  InferenceThrottle({this.minInterval = const Duration(milliseconds: 900)});

  final Duration minInterval;
  DateTime? _lastRunAt;

  Future<void> waitTurn() async {
    final now = DateTime.now();
    final lastRunAt = _lastRunAt;
    if (lastRunAt != null) {
      final remaining = minInterval - now.difference(lastRunAt);
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
    }
    _lastRunAt = DateTime.now();
  }
}
