import 'package:dart_frog/dart_frog.dart';

import '../../secret.dart';

Response onRequest(RequestContext context) {
  final authUrl = Uri.parse('$keycloakBaseUrl/auth').replace(queryParameters: {
    'client_id': clientId,
    'redirect_uri': redirectUri,
    'response_type': 'code',
    'scope': 'openid profile email',
  }).toString();

  return Response.json(
    body: {
      'status': 'success',
      'message': 'Login URL generated successfully',
      'data': {
        'login_url': authUrl,
      },
    },
  );
}
