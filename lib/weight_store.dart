import 'package:flutter/services.dart';

import 'numbers.dart';

class WeightStore {
  static const _channel = MethodChannel('para_calc/weight');

  Future<String> load() async {
    final raw = await _channel.invokeMethod<String>('load');
    final value = parseHundredths(raw ?? '');
    return value == null ? '' : decimal(value);
  }

  Future<void> save(String text) async {
    final value = parseHundredths(text);
    if (text.isNotEmpty && value == null) return;
    await _channel.invokeMethod<void>(
      'save',
      value == null ? null : decimal(value),
    );
  }
}
