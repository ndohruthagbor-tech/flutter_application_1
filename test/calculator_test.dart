import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/calculator.dart';

void main() {
  final calc = Calculator();

  test('basic arithmetic', () {
    expect(calc.evaluate('1+2'), 3.0);
    expect(calc.evaluate('2*3+4'), 10.0);
    expect(calc.evaluate('2+3*4'), 14.0);
    expect(calc.evaluate('10/4'), closeTo(2.5, 1e-12));
  });

  test('exponent and parentheses', () {
    expect(calc.evaluate('2^3'), 8.0);
    expect(calc.evaluate('(2+3)^2'), 25.0);
  });

  test('functions and constants', () {
    expect(calc.evaluate('pi'), closeTo(3.141592653589793, 1e-12));
    expect(calc.evaluate('sqrt(9)'), 3.0);
    expect(calc.evaluate('ln(e)'), closeTo(1.0, 1e-12));
  });

  test('factorial', () {
    expect(calc.evaluate('5!'), 120.0);
    expect(() => calc.evaluate('3.5!'), throwsRangeError);
  });

  test('trig degrees vs radians', () {
    calc.setDegrees(true);
    expect(calc.evaluate('sin(90)'), closeTo(1.0, 1e-12));
    calc.setDegrees(false);
    expect(calc.evaluate('sin(3.141592653589793/2)'), closeTo(1.0, 1e-12));
  });
}
