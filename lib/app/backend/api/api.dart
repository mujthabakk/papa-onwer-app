import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/session.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/app_country.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class ApiService extends GetxService {
  final String appBaseUrl;
  final SharedPreferencesManager sharedPreferencesManager;
  static const String connectionIssue = 'Connection failed!';
  final int timeoutInSeconds = 30;
  static const int uploadTimeoutInSeconds = 90;

  ApiService({
    required this.appBaseUrl,
    required this.sharedPreferencesManager,
  });

  String _currentLang() {
    return sharedPreferencesManager.getString('language') ??
        AppConstants.defaultLanguageApp;
  }

  String _appCountry() =>
      AppCountry.headerValue(sharedPreferencesManager);

  Map<String, String> _languageHeaders() {
    final lang = _currentLang();
    final country = _appCountry();
    return {
      'Accept': 'application/json',
      'X-App-Language': lang,
      'Accept-Language': lang,
      if (country.isNotEmpty) 'X-App-Country': country,
    };
  }

  String _withLangUri(String uri) {
    final lang = _currentLang();
    final base = _fullUrl(uri);
    final uriObj = Uri.parse(base);
    final merged = Map<String, String>.from(uriObj.queryParameters);
    merged['lang'] = lang;
    return uriObj.replace(queryParameters: merged).toString();
  }

  bool _isPaymentUri(String uri) {
    return uri.contains('/payments/') ||
        uri.contains('/upgrade/generatePaymentUrl') ||
        uri.contains('/upgrade/verifyPayment');
  }

  dynamic _withLangBody(dynamic body, {String uri = ''}) {
    final lang = _currentLang();
    final country = _appCountry();
    final uid = sharedPreferencesManager.getString('uid') ?? '';
    if (body == null) {
      return {
        'lang': lang,
        if (country.isNotEmpty) 'country': country,
        if (country.isNotEmpty) 'preferred_country': country,
        if (_isPaymentUri(uri) && uid.isNotEmpty) 'uid': uid,
      };
    }
    if (body is Map) {
      final map = Map<String, dynamic>.from(body);
      map['lang'] = lang;
      if (country.isNotEmpty) {
        map.putIfAbsent('country', () => country);
        map.putIfAbsent('preferred_country', () => country);
      }
      if (_isPaymentUri(uri) &&
          uid.isNotEmpty &&
          (map['uid'] == null || '${map['uid']}'.isEmpty)) {
        map['uid'] = uid;
      }
      return map;
    }
    return body;
  }

  String _fullUrl(String uri) => '$appBaseUrl$uri';

  String _pretty(dynamic data) {
    try {
      if (data == null) return 'null';
      if (data is String) {
        if (data.isEmpty) return data;
        return const JsonEncoder.withIndent('  ').convert(jsonDecode(data));
      }
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  void _logRequest(String method, String uri, {dynamic params}) {
    if (!kDebugMode) return;
    debugPrint('╔════════ API REQUEST ════════');
    debugPrint('║ Method : $method');
    debugPrint('║ Base URL : $appBaseUrl');
    debugPrint('║ Endpoint : $uri');
    debugPrint('║ Full URL : ${_withLangUri(uri)}');
    debugPrint('║ Lang : ${_currentLang()}');
    debugPrint('║ Country : ${_appCountry()}');
    debugPrint('║ Params : ${_pretty(params)}');
    debugPrint('╚═════════════════════════════');
  }

  void _logResponse(String method, String uri, http.Response res) {
    if (!kDebugMode) return;
    debugPrint('╔════════ API RESPONSE ═══════');
    debugPrint('║ Method : $method');
    debugPrint('║ Full URL : ${_withLangUri(uri)}');
    debugPrint('║ Status : ${res.statusCode} ${res.reasonPhrase ?? ''}');
    final isLocaleCatalog = uri.contains('getUiStrings') ||
        uri.contains('getLanguages');
    // The CRM login answer holds a token: never write it to the log.
    final holdsToken = uri.contains('crm/v1/auth');
    debugPrint(
      holdsToken
          ? '║ Response : hidden (holds a token)'
          : isLocaleCatalog
              ? '║ Response : locale strings (${res.body.length} chars)'
              : '║ Response : ${_pretty(res.body)}',
    );
    debugPrint('╚═════════════════════════════');
  }

  void _logError(String method, String uri, Object error, {dynamic params}) {
    if (!kDebugMode) return;
    debugPrint('╔════════ API ERROR ══════════');
    debugPrint('║ Method : $method');
    debugPrint('║ Full URL : ${_withLangUri(uri)}');
    debugPrint('║ Params : ${_pretty(params)}');
    debugPrint('║ Error : $error');
    debugPrint('╚═════════════════════════════');
  }

  Future<Response> getPublic(String uri) async {
    _logRequest('GET', uri);
    try {
      http.Response response = await http.get(
        Uri.parse(_withLangUri(uri)),
        headers: _languageHeaders(),
      ).timeout(Duration(seconds: timeoutInSeconds));
      _logResponse('GET', uri, response);
      return parseResponse(response, uri);
    } catch (e) {
      _logError('GET', uri, e);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  Future<Response> getPrivate(String uri, String token) async {
    _logRequest('GET', uri);
    try {
      http.Response response = await http.get(
        Uri.parse(_withLangUri(uri)),
        headers: {
          'Authorization': 'Bearer $token',
          ..._languageHeaders(),
        },
      ).timeout(Duration(seconds: timeoutInSeconds));
      _logResponse('GET', uri, response);
      return parseResponse(response, uri, sentToken: token);
    } catch (e) {
      _logError('GET', uri, e);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  Future<Response> postPrivateMultipart(
    String uri,
    Map<String, dynamic> body,
    String token, {
    XFile? file,
    String fileKey = 'image',
  }) async {
    _logRequest('POST-MULTIPART', uri, params: {
      ...body,
      if (file != null) fileKey: file.path,
    });
    try {
      final request =
          http.MultipartRequest('POST', Uri.parse(_withLangUri(uri)));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        ..._languageHeaders(),
      });
      _flattenMultipartFields(request.fields, body);
      if (file != null && file.path.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath(
          fileKey,
          file.path,
          filename: file.name.isNotEmpty
              ? file.name
              : file.path.split('/').last,
        ));
      }
      const limit = Duration(seconds: uploadTimeoutInSeconds);
      final streamed = await request.send().timeout(limit);
      final response =
          await http.Response.fromStream(streamed).timeout(limit);
      _logResponse('POST-MULTIPART', uri, response);
      return parseResponse(response, uri, sentToken: token);
    } catch (e) {
      _logError('POST-MULTIPART', uri, e, params: body);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  void _flattenMultipartFields(
    Map<String, String> fields,
    dynamic value, [
    String prefix = '',
  ]) {
    if (value == null) return;
    if (value is Map) {
      value.forEach((key, nested) {
        final next = prefix.isEmpty ? '$key' : '$prefix[$key]';
        _flattenMultipartFields(fields, nested, next);
      });
      return;
    }
    if (value is List) {
      for (var i = 0; i < value.length; i++) {
        _flattenMultipartFields(fields, value[i], '$prefix[$i]');
      }
      return;
    }
    if (prefix.isEmpty) return;
    fields[prefix] = value.toString();
  }

  Future<Response> uploadFiles(
    String uri,
    List<MultipartBody> multipartBody,
  ) async {
    final params = {
      for (final part in multipartBody) part.key: part.file.path,
    };
    _logRequest('POST', uri, params: params);
    try {
      http.MultipartRequest request =
          http.MultipartRequest('POST', Uri.parse(_withLangUri(uri)));
      // Signup uploads run before login, so the token is optional here.
      final token = sharedPreferencesManager.getString('token') ?? '';
      request.headers.addAll({
        ..._languageHeaders(),
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      });
      for (MultipartBody multipart in multipartBody) {
        final bytes = await multipart.file.readAsBytes();
        final filename = multipart.file.name.isNotEmpty
            ? multipart.file.name
            : multipart.file.path.split('/').last;
        request.files.add(http.MultipartFile.fromBytes(
          multipart.key,
          bytes,
          filename: filename,
        ));
      }
      const limit = Duration(seconds: uploadTimeoutInSeconds);
      final streamed = await request.send().timeout(limit);
      final response =
          await http.Response.fromStream(streamed).timeout(limit);
      _logResponse('POST', uri, response);
      return parseResponse(response, uri, sentToken: token);
    } catch (e) {
      _logError('POST', uri, e, params: params);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  Future<Response> postPublic(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    final payload = _withLangBody(body, uri: uri);
    _logRequest('POST', uri, params: payload);
    try {
      http.Response response = await http
          .post(
            Uri.parse(_withLangUri(uri)),
            headers: {
              'Content-Type': 'application/json',
              ..._languageHeaders(),
              if (headers != null) ...headers,
            },
            body: jsonEncode(payload),
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      _logResponse('POST', uri, response);
      return parseResponse(response, uri);
    } catch (e) {
      _logError('POST', uri, e, params: payload);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  Future<Response> postPrivate(
    String uri,
    dynamic body,
    String token,
  ) async {
    final payload = _withLangBody(body, uri: uri);
    _logRequest('POST', uri, params: payload);
    try {
      http.Response response = await http.post(
        Uri.parse(_withLangUri(uri)),
        body: jsonEncode(payload),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          ..._languageHeaders(),
        },
      ).timeout(Duration(seconds: timeoutInSeconds));
      _logResponse('POST', uri, response);
      return parseResponse(response, uri, sentToken: token);
    } catch (e) {
      _logError('POST', uri, e, params: payload);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  Future<Response> logout(
    String uri,
    String token,
  ) async {
    _logRequest('POST', uri);
    try {
      http.Response response = await http.post(
        Uri.parse(_withLangUri(uri)),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          ..._languageHeaders(),
        },
      ).timeout(Duration(seconds: timeoutInSeconds));
      _logResponse('POST', uri, response);
      return parseResponse(response, uri, sentToken: token);
    } catch (e) {
      _logError('POST', uri, e);
      return const Response(statusCode: 1, statusText: connectionIssue);
    }
  }

  Response parseResponse(
    http.Response res,
    String uri, {
    String sentToken = '',
  }) {
    dynamic body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {
      // Not JSON (for example an HTML error page): keep the real status code
      // and the raw text in bodyString.
      body = null;
    }
    var response = Response(
      body: body,
      bodyString: res.body,
      headers: res.headers,
      statusCode: res.statusCode,
      statusText: res.reasonPhrase,
    );
    if (!isOk(response)) {
      response = Response(
        body: body,
        bodyString: res.body,
        headers: res.headers,
        statusCode: res.statusCode,
        statusText: errorMessage(response),
      );
    }
    if (res.statusCode == 401 && _isSessionCall(uri)) {
      SessionManager.expire(sharedPreferencesManager, sentToken);
    }
    return response;
  }

  /// False for calls where 401 means "wrong password / code", and for logout.
  static bool _isSessionCall(String uri) {
    final path = uri.toLowerCase();
    return !path.contains('login') &&
        !path.contains('password') &&
        !path.contains('otp') &&
        !path.contains('logout');
  }

  /// True only for a 2xx answer that the server did not reject in the body.
  /// The backend often sends HTTP 200 with `success: false`.
  static bool isOk(Response? response) {
    final status = response?.statusCode ?? 0;
    if (status < 200 || status > 299) return false;
    final body = response!.body;
    if (body is Map) {
      final success = body['success'];
      return success != false && success?.toString() != 'false';
    }
    if (body == null) return (response.bodyString ?? '').trim().isEmpty;
    return body is! String;
  }

  /// JSON object or an empty map. Never throws.
  static Map<String, dynamic> parseMap(dynamic value) {
    if (value is! Map) return <String, dynamic>{};
    return value.map((key, item) => MapEntry(key.toString(), item));
  }

  /// JSON list or an empty list. Also reads lists the API saved as JSON text
  /// (for example `images: "[]"`). Never throws.
  static List<dynamic> asList(dynamic value) {
    if (value is List) return value;
    if (value is String && value.trimLeft().startsWith('[')) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return decoded;
      } catch (_) {}
    }
    return <dynamic>[];
  }

  /// List of JSON objects; anything else in the list is skipped.
  static List<Map<String, dynamic>> asMapList(dynamic value) =>
      asList(value).whereType<Map>().map(parseMap).toList();

  /// Adds encoded query parameters to a path. Null and empty values are left
  /// out.
  static String withQuery(String path, Map<String, dynamic> params) {
    final clean = <String, String>{
      for (final entry in params.entries)
        if (entry.value != null && entry.value.toString().isNotEmpty)
          entry.key: entry.value.toString(),
    };
    if (clean.isEmpty) return path;
    return '$path?${Uri(queryParameters: clean).query}';
  }

  /// Text that is safe to show to the user, whatever shape the error has.
  static String errorMessage(Response? response) {
    final status = response?.statusCode ?? 0;
    if (status <= 1) return connectionIssue;
    final body = parseMap(response!.body);
    final message = _flattenMessage(body['message']);
    if (message.toLowerCase().startsWith('validation error')) {
      // Laravel sends the field errors as `errors`, or unnamed as `0`.
      final details = _flattenMessage(body['errors'] ?? body['0']);
      if (details.isNotEmpty) return details;
    }
    if (message.isNotEmpty) return message;
    final error = _flattenMessage(body['error'] ?? body['errors']);
    if (error.isNotEmpty) return error;
    if (status == 401) return 'Session expired!';
    if (status >= 500) return 'Server error. Please try again later.';
    return 'Something went wrong';
  }

  static String _flattenMessage(dynamic value) {
    if (value == null || value is bool) return '';
    if (value is Map) return _flattenMessage(value.values.toList());
    if (value is List) {
      return value.map(_flattenMessage).where((e) => e.isNotEmpty).join('\n');
    }
    final text = value.toString().trim();
    return text == 'null' ? '' : text;
  }
}

extension ApiResponse on Response {
  /// See [ApiService.isOk].
  bool get isSuccess => ApiService.isOk(this);

  /// The body as a map; empty when it is not a JSON object.
  Map<String, dynamic> get jsonMap => ApiService.parseMap(body);
}

class MultipartBody {
  String key;
  XFile file;
  MultipartBody(this.key, this.file);
}
