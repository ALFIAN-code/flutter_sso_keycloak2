import 'package:dart_frog/dart_frog.dart';
import 'package:http/http.dart' as http;
import '../../lib/session_store.dart';
import '../../secret.dart';

const keycloakLogoutUrl =
    'http://localhost:8080/realms/$realm/protocol/openid-connect/logout';

Future<Response> onRequest(RequestContext context) async {
  final sessionId = context.request.uri.queryParameters['session_id'];
  final session = sessionId != null ? getSession(sessionId) : null;

  if (session == null) {
    return Response(statusCode: 401, body: 'Invalid session');
  }

  final refreshToken = session['refresh_token'];

  await http.post(
    Uri.parse(keycloakLogoutUrl),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: {
      'client_id': clientId,
      'client_secret': secret,
      'refresh_token': refreshToken,
    },
  );

  deleteSession(sessionId!);

  return Response.json(
    body: {"success": true, "message": "Logout berhasil"},
  );
}
