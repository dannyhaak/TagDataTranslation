import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tag_data_translation/tag_data_translation.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  String encode(String input, String params) =>
      TDTEngine.binaryToHex(TDTEngine.translate(input, 'BINARY', params: params));

  test('encodes a GRAI', () {
    expect(encode('grai=8710398000019400', 'gs1companyprefixlength=7;taglength=96;filter=0'), '331613a3f800004000000190');
  });

  test('encodes a Digital Link with +AIDC data', () {
    expect(encode('https://id.gs1.org/01/00614141123452/21/XYZ-123?10=LOT42', 'filter=0;datatoggle=1'),
        'f7800614141123452675d867ed76dc4194b393e36000');
  });

  test('reports invalid input', () {
    expect(() => TDTEngine.translate('not an epc', 'BINARY'), throwsA(isA<TranslationError>()));
    expect(TDTEngine.tryTranslate('not an epc', 'BINARY'), isNull);
  });
}
