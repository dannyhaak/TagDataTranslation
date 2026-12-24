import 'package:flutter_test/flutter_test.dart';
import 'package:tag_data_translation/tag_data_translation.dart';

void main() {
  // SGTIN-198 example, urn:epc:tag:sgtin-198:3.0614141.712345.32a%2Fb
  const hex = '3674257bf6b7a659b2c2bf100000000000000000000000000000';

  test('converts in both directions', () {
    expect(TDTEngine.hexToBinary('30Af'), '0011000010101111');
    expect(TDTEngine.binaryToHex(TDTEngine.hexToBinary(hex)), hex);
    expect(TDTEngine.hexToBinary(''), '');
    expect(TDTEngine.binaryToHex(''), '');
  });

  test('fills the hex value up at the end', () {
    final binary = TDTEngine.hexToBinary(hex).substring(0, 198);
    expect(TDTEngine.binaryToHex(binary), hex);
    expect(TDTEngine.binaryToHex('1'), '8000');
  });

  test('rejects invalid characters', () {
    for (final text in ['30xy', '+1', ' 1', '30\u0000']) {
      expect(() => TDTEngine.hexToBinary(text), throwsFormatException);
    }
    for (final text in ['+101', ' 101', '-101', '0121']) {
      expect(() => TDTEngine.binaryToHex(text), throwsFormatException);
    }
  });
}
