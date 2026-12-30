import 'package:flutter_test/flutter_test.dart';
import 'package:sweeper/core/utils/format_duration.dart';

void main() {
  test('shows hours only when there are any', () {
    expect(formatDuration(const Duration(seconds: 9)), '00:09');
    expect(formatDuration(const Duration(minutes: 59, seconds: 59)), '59:59');
    expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
  });
}
