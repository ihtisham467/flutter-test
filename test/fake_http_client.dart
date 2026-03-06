import 'dart:convert';

import 'package:http/http.dart' as http;

/// Fake HTTP client for testing. Returns configurable status and body per method (GET, POST, PUT, DELETE).
/// Extends [http.BaseClient] so we only implement [send]; all methods (get, post, put, delete) go through it.
class FakeHttpClient extends http.BaseClient {
  int getStatus = 200;
  String getBody = '[]';
  int postStatus = 201;
  String postBody = '{}';
  int putStatus = 200;
  String putBody = '{}';
  int deleteStatus = 200;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    int status;
    String body;
    switch (request.method) {
      case 'GET':
        status = getStatus;
        body = getBody;
        break;
      case 'POST':
        status = postStatus;
        body = postBody;
        break;
      case 'PUT':
        status = putStatus;
        body = putBody;
        break;
      case 'DELETE':
        status = deleteStatus;
        body = '';
        break;
      default:
        status = 404;
        body = '';
    }
    return http.StreamedResponse(
      Stream.fromIterable([utf8.encode(body)]),
      status,
    );
  }
}
