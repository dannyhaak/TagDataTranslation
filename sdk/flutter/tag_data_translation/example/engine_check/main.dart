// checks the engine inside a real app, scripts/test-ios.sh reads the result file
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:tag_data_translation/tag_data_translation.dart';

String _encode(String input, String params) =>
    TDTEngine.binaryToHex(TDTEngine.translate(input, 'BINARY', params: params));

String _error(String input) {
  try {
    return TDTEngine.translate(input, 'BINARY');
  } on TranslationError {
    return 'TranslationError';
  }
}

void main() {
  final lines = <String>[];
  var failed = false;

  void check(String name, String Function() actual, String expected) {
    String result;
    try {
      result = actual();
    } catch (e) {
      result = 'threw $e';
    }
    final ok = result == expected;
    failed = failed || !ok;
    lines.add('${ok ? 'ok  ' : 'FAIL'} $name: $result${ok ? '' : ', expected $expected'}');
  }

  check('GRAI-96', () => _encode('grai=8710398000019400', 'gs1companyprefixlength=7;taglength=96;filter=0'),
      '331613a3f800004000000190');
  check(
      'SGTIN+ with +AIDC data',
      () => _encode('https://id.gs1.org/01/00614141123452/21/XYZ-123?10=LOT42', 'filter=0;datatoggle=1'),
      'f7800614141123452675d867ed76dc4194b393e36000');
  check('invalid input', () => _error('not an epc'), 'TranslationError');
  check('invalid input without exception', () => '${TDTEngine.tryTranslate('not an epc', 'BINARY')}', 'null');
  lines.add(failed ? 'RESULT failed' : 'RESULT passed');

  // write a temporary file first, so the script never reads half a result
  final file = File('${Directory.systemTemp.path}/engine_check.tmp')..writeAsStringSync('${lines.join('\n')}\n');
  file.renameSync('${Directory.systemTemp.path}/engine_check.txt');
  runApp(const SizedBox());
}
