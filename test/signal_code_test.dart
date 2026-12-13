import 'package:dataghar/data/connect/signal_code.dart';
import 'package:flutter_test/flutter_test.dart';

String sdp(String print) => 'v=0\r\na=fingerprint:sha-256 $print\r\n';

void main() {
  test('a code survives copying with line breaks', () {
    final code = encodeSignal('offer', sdp('AB:CD'));
    final wrapped = ' ${code.substring(0, 10)}\n${code.substring(10)} ';
    expect(decodeSignal(wrapped), ('offer', sdp('AB:CD')));
  });

  test('other text and cut-off codes are rejected', () {
    final code = encodeSignal('offer', sdp('AB:CD'));
    for (final bad in ['hello', code.substring(0, code.length - 9), 'DG1:%%']) {
      expect(() => decodeSignal(bad), throwsFormatException);
    }
  });

  test('both sides get the same confirmation number', () {
    final a = confirmationCode(sdp('AB:CD'), sdp('12:34'));
    expect(a, confirmationCode(sdp('12:34'), sdp('ab:cd')));
    expect(a, matches(r'^\d{6}$'));
    expect(a, isNot(confirmationCode(sdp('AB:CD'), sdp('12:35'))));
  });
}
