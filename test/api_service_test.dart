import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/services/pusher_manager.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';

Response answer(int status, dynamic body) => Response(
    statusCode: status,
    body: body,
    bodyString: body == null ? '' : body.toString());

void main() {
  group('isOk', () {
    test('accepts any 2xx answer', () {
      expect(ApiService.isOk(answer(200, {'success': true})), isTrue);
      expect(ApiService.isOk(answer(201, {'data': []})), isTrue);
      expect(ApiService.isOk(answer(204, null)), isTrue);
    });
    test('rejects success:false sent with HTTP 200', () {
      expect(answer(200, {'success': false}).isSuccess, isFalse);
      expect(answer(200, {'success': 'false'}).isSuccess, isFalse);
    });
    test('rejects errors, HTML pages and no answer', () {
      expect(ApiService.isOk(null), isFalse);
      expect(ApiService.isOk(answer(1, null)), isFalse);
      expect(ApiService.isOk(answer(500, {'success': true})), isFalse);
      expect(ApiService.isOk(answer(200, '<html></html>')), isFalse);
    });
  });

  test('map and list helpers never throw', () {
    expect(ApiService.parseMap(null), isEmpty);
    expect(ApiService.parseMap('text'), isEmpty);
    expect(ApiService.parseMap({1: 'a'}), {'1': 'a'});
    expect(ApiService.asList({'a': 1}), isEmpty);
    expect(ApiService.asList('["a","b"]'), ['a', 'b']);
    expect(ApiService.asList('[broken'), isEmpty);
    expect(ApiService.asMapList([{'id': 1}, null, 'x']), [{'id': 1}]);
  });

  test('withQuery encodes values and leaves empty ones out', () {
    expect(ApiService.withQuery('a/b', {}), 'a/b');
    expect(ApiService.withQuery('a/b', {'x': null, 'y': ''}), 'a/b');
    final uri = Uri.parse(ApiService.withQuery('a/b', {'q': 'A & B', 'id': 3}));
    expect(uri.queryParameters, {'q': 'A & B', 'id': '3'});
  });

  group('errorMessage', () {
    test('reads every message shape', () {
      expect(ApiService.errorMessage(answer(422, {'message': 'Nope'})), 'Nope');
      expect(
          ApiService.errorMessage(answer(422, {
            'message': ['a', 'b']
          })),
          'a\nb');
      expect(
          ApiService.errorMessage(answer(422, {
            'message': 'Validation Error.',
            'errors': {
              'email': ['Email is taken']
            }
          })),
          'Email is taken');
    });
    test('never shows a raw server page', () {
      final text = ApiService.errorMessage(answer(500, '<html>trace</html>'));
      expect(text, isNot(contains('html')));
      expect(text, isNotEmpty);
    });
  });

  group('parseResponse', () {
    final api = ApiService(
      appBaseUrl: 'https://example.com/',
      sharedPreferencesManager:
          SharedPreferencesManager(sharedPreferences: null),
    );
    test('keeps the real status of a non-JSON error', () {
      final r = api.parseResponse(
          http.Response('<html>Bad gateway</html>', 502), 'api/x');
      expect(r.statusCode, 502);
      expect(r.isSuccess, isFalse);
    });
    test('keeps 201 and the JSON body', () {
      final r = api.parseResponse(
          http.Response(jsonEncode({'data': 5}), 201), 'api/x');
      expect(r.isSuccess, isTrue);
      expect(r.jsonMap['data'], 5);
    });
  });

  test('Pusher state check ignores letter case', () {
    expect(PusherManager.isConnectedState('CONNECTED'), isTrue);
    expect(PusherManager.isConnectedState('connected'), isTrue);
    expect(PusherManager.isConnectedState('DISCONNECTED'), isFalse);
    expect(PusherManager.isConnectedState(null), isFalse);
  });
}
