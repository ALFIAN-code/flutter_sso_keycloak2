import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:http/http.dart' as http;
import '../../lib/session_store.dart';
import '../../secret.dart';

// const keycloakTokenUrl =
//     'https://keycloak.example.com/realms/myrealm/protocol/openid-connect/token';

Future<Response> onRequest(RequestContext context) async {
  final sessionId = context.request.uri.queryParameters['session_id'];
  final session = sessionId != null ? getSession(sessionId) : null;

  if (session == null) {
    return Response(statusCode: 401, body: 'Invalid session');
  }

  final refreshToken = session['refresh_token'];
  final res = await http.post(
    Uri.parse('$keycloakBaseUrl/token'),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: {
      'grant_type': 'refresh_token',
      'refresh_token': refreshToken,
      'client_id': clientId,
      'client_secret': secret,
    },
  );

  if (res.statusCode != 200) {
    return Response(statusCode: 400, body: 'Refresh failed');
  }

  final tokenData = jsonDecode(res.body) as Map<String, dynamic>;
  updateSession(sessionId!, tokenData);

  return Response.json(
    body: {
      'status': 'success',
      'message': 'Token refreshed successfully.',
    },
  );
}
