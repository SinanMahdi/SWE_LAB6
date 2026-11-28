import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/money.dart';

void main() {
  test('formats integer poisha as taka with two decimals', () {
    expect(formatTaka(50000), '৳500.00');
    expect(formatTaka(100000), '৳1000.00');
    expect(formatTaka(37550), '৳375.50');
    expect(formatTaka(5), '৳0.05');
  });
}
