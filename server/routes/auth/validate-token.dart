import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:http/http.dart' as http;
import '../../lib/session_store.dart';
import '../../secret.dart';

Future<Response> onRequest(RequestContext context) async {
  final sessionId = context.request.uri.queryParameters['session_id'];
  final session = sessionId != null ? getSession(sessionId) : null;

  if (session == null) {
    return Response(statusCode: 401, body: 'Invalid session');
  }

  final accessToken = session['access_token'];

  final res = await http.post(
    Uri.parse(keycloakIntrospectUrl),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: {
      'token': accessToken,
      'client_id': clientId,
      'client_secret': secret,
    },
  );

  if (res.statusCode != 200) {
    return Response(statusCode: 400, body: 'Introspection failed');
  }

  final isActive = jsonDecode(res.body)['active'] as bool;
  return Response.json(
    body: {
      'status': 'success',
      'message': 'Token is valid',
      'data': {'active': isActive},
    },
  );
}
