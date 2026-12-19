import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:huddle_server/src/business/gnani.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

/// Checks requests against the contracts documented at docs.gnani.ai.
void main() {
  http.Response json(Object body, [int status = 200]) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
  );

  test('transcribe sends the clip and reads the detected language', () async {
    late http.Request sent;
    final gnani = Gnani(
      'key',
      client: MockClient((r) async {
        sent = r;
        return json({
          'success': true,
          'transcript': 'ఎక్కడికి వెళ్ళాలి',
          'detected_language_code': 'te-IN',
        });
      }),
    );
    final heard = await gnani.transcribe(ByteData(4), AppLanguage.values);
    expect(sent.url.toString(), 'https://api.vachana.ai/stt/v3');
    expect(sent.headers['X-API-Key-ID'], 'key');
    expect(latin1.decode(sent.bodyBytes), contains('en-IN,hi-IN,te-IN'));
    expect(heard, (text: 'ఎక్కడికి వెళ్ళాలి', language: AppLanguage.te));
  });

  test('translate returns only the model reply', () async {
    final gnani = Gnani(
      'key',
      client: MockClient(
        (r) async => json({
          'choices': [
            {
              'message': {'content': ' ठीक है \n'},
            },
          ],
        }),
      ),
    );
    expect(await gnani.translate('OK', AppLanguage.hi), 'ठीक है');
  });

  test('a refused request is an error, not silent text', () async {
    final gnani = Gnani(
      'bad',
      client: MockClient((r) async => json({'success': false}, 401)),
    );
    expect(
      gnani.speak('OK', AppLanguage.en),
      throwsA(isA<http.ClientException>()),
    );
  });
}
