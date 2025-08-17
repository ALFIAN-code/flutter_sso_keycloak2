// Penyimpanan session sederhana di memori
final sessions = <String, Map<String, dynamic>>{};

String createSession(Map<String, dynamic> tokenData) {
  final id = DateTime.now().millisecondsSinceEpoch.toString();
  print('Creating session with ID: $id');
  print('Token data: $tokenData');

  sessions[id] = tokenData;
  print('Session stored. Total sessions: ${sessions.length}');
  print('All session IDs: ${sessions.keys.toList()}');

  return id;
}

Map<String, dynamic>? getSession(String id) {
  print('Looking for session ID: $id');
  print('Available sessions: ${sessions.keys.toList()}');
  return sessions[id];
}

void updateSession(String id, Map<String, dynamic> tokenData) {
  sessions[id] = tokenData;
}

void deleteSession(String id) {
  sessions.remove(id);
}
