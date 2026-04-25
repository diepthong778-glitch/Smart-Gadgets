import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gadgets/core/utils/money.dart';

void main() {
  test('parseVndInput supports common Vietnamese money shortcuts', () {
    expect(parseVndInput('35k'), 35000);
    expect(parseVndInput('100k'), 100000);
    expect(parseVndInput('1tr'), 1000000);
    expect(parseVndInput('1.5tr'), 1500000);
    expect(parseVndInput('35000'), 35000);
    expect(parseVndInput('35.000'), 35000);
    expect(parseVndInput('abc'), 0);
  });
}
