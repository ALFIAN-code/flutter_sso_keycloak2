import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:http/http.dart' as http;
import '../../lib/session_store.dart';
import '../../secret.dart';

Future<Response> onRequest(RequestContext context) async {
  final code = context.request.uri.queryParameters['code'];
  if (code == null) {
    return Response(statusCode: 400, body: 'Missing code');
  }

  final res = await http.post(
    Uri.parse('$keycloakBaseUrl/token'),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: {
      'grant_type': 'authorization_code',
      'code': code,
      'redirect_uri': redirectUri,
      'client_id': clientId,
      'client_secret': secret,
    },
  );

  if (res.statusCode != 200) {
    print('Token exchange failed: ${res.body}');
    return Response(statusCode: 400, body: 'Token exchange failed');
  }
  print('Token exchange successful: ${res.body}');
  final tokenData = jsonDecode(res.body) as Map<String, dynamic>;
  final sessionId = createSession(tokenData);
  print('Session created with ID: $sessionId');

  return Response(
    statusCode: 302,
    headers: {
      'Location': '$deeplinkMobile://auth/success?session_id=$sessionId',
    },
  );
}
