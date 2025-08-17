import 'package:dart_frog/dart_frog.dart';
import '../../lib/session_store.dart';

Response onRequest(RequestContext context) {
  final sessionId = context.request.uri.queryParameters['session_id'];

  // Perbaikan: Tambahkan validasi sessionId terlebih dahulu
  if (sessionId == null || sessionId.isEmpty) {
    return Response.json(
      statusCode: 400,
      body: {
        'status': 'error',
        'message': 'Session ID is required',
        'data': null,
      },
    );
  }

  final session = getSession(sessionId);

  print('Session ID from client: $sessionId');
  print('Session Data: $session');

  if (session == null) {
    return Response.json(
      statusCode: 401,
      body: {
        'status': 'error',
        'message': 'Please log in again to obtain a new session.',
        'data': null,
      },
    );
  }

  return Response.json(
    body: {
      'status': 'success',
      'message': 'Token retrieved successfully.',
      'data': {
        'access_token': session['access_token'],
      },
    },
  );
}
