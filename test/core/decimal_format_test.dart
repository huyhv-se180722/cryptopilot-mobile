import 'package:cryptopilot_mobile/core/format/decimal_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tick size gives the fraction digits', () {
    expect(decimalPlaces('0.01000000'), 2);
    expect(decimalPlaces('0.00001000'), 5);
    expect(decimalPlaces('1.00000000'), 0);
    expect(decimalPlaces(null), 0);
  });

  test('an input field gets the decimal without padding or grouping', () {
    expect(editableDecimal('5.00000000'), '5');
    expect(editableDecimal('1.500'), '1.5');
    expect(editableDecimal('12345.67000000'), '12345.67');
    expect(editableDecimal('0.000100000000'), '0.0001');
    expect(editableDecimal(null), '');
    expect(editableDecimal('abc'), 'abc');
  });

  test('prices round half away from zero at the tick and group thousands', () {
    expect(formatPrice('67210.505', '0.01'), '67,210.51');
    expect(formatPrice('0.123456', '0.0001'), '0.1235');
    expect(formatPrice('1234567', '1'), '1,234,567');
    expect(formatPrice('-1234.5', '0.1'), '-1,234.5');
    expect(formatPrice(null, '0.01'), '--');
    expect(formatPrice('abc', '0.01'), '--');
  });

  test('changes always carry a sign (never colour alone)', () {
    expect(formatSignedPercent('1.2345'), '+1.23%');
    expect(formatSignedPercent('-0.8'), '−0.80%');
    expect(formatSignedPercent('0.001'), '0.00%');
    expect(directionOf('-0.8'), Direction.down);
    expect(directionOf('0'), Direction.flat);
    expect(directionOf('2'), Direction.up);
  });

  test('the funding rate is a fraction shown as a percent', () {
    expect(formatFractionAsPercent('0.0001'), '+0.0100%');
    expect(formatFractionAsPercent('-0.00025'), '−0.0250%');
  });

  test('volumes are compact as on the web', () {
    expect(formatCompact('1139455120.42'), '1.14B');
    expect(formatCompact('25000000'), '25.00M');
    expect(formatCompact('1500'), '1.50K');
    expect(formatCompact('999.5'), '999.50');
    expect(formatCompact('12345678901234'), '12.35T');
  });

  test('decimals compare exactly', () {
    expect(compareDecimal('0.30', '0.3'), 0);
    expect(
      compareDecimal('100000000000000000.01', '100000000000000000.02'),
      -1,
    );
    expect(compareDecimal(null, '1'), lessThan(0));
  });

  test('backend decimals lose their trailing zeros (device check)', () {
    expect(formatTrimmed('73852.320000000000'), '73,852.32');
    // Signed (release check 2026-12-08): − and +, none at zero.
    expect(formatSignedTrimmed('-0.500000000000'), '−0.50');
    expect(formatSignedTrimmed('1234.567000'), '+1,234.567');
    expect(formatSignedTrimmed('0.000000'), '0.00');
    expect(formatSignedTrimmed(null), '--');
    expect(formatSignedPercent('-1070.756'), '−1,070.76%');
    expect(formatTrimmed('0.002000000000'), '0.002');
    expect(formatTrimmed('5.000000000000'), '5');
    expect(formatTrimmed(null), '--');
    expect(formatTrimmed('-0.500000000000', keep: 2), '-0.50');
    expect(formatTrimmed('19.5', keep: 2), '19.5');
    expect(formatTrimmed('1200', keep: 2), '1,200');
  });

  test('a cost without its pair: 2 decimals from 1 up, 6 below', () {
    expect(formatCost('79361.667533661822'), '79,361.67');
    expect(formatCost('0.0123456789'), '0.012346');
    expect(formatCost('0.5'), '0.5');
    expect(formatCost(null), '--');
  });
}
