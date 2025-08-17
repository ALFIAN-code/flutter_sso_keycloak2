import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  return Response.json(
    body: {
      'status': 'success',
      'message': 'Ini data rahasia 🚀',
      'data':
          'Ini adalah data rahasia yang hanya bisa diakses oleh user yang sudah login.',
    },
  );
}
