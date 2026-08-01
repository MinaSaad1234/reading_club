import 'dart:convert';
import 'dart:io';

final List<WebSocket> _clients = [];

Map<String, dynamic> state = {
  'questions': [
    {'id': '1', 'author': 'Layla M.', 'avatar': 'L', 'text': 'How do instance variables differ from local variables in terms of scope and lifetime?', 'votes': 8},
    {'id': '2', 'author': 'Omar K.', 'avatar': 'O', 'text': 'What is the difference between pass-by-value and pass-by-reference in Java?', 'votes': 6},
    {'id': '3', 'author': 'Sara T.', 'avatar': 'S', 'text': 'Can you explain encapsulation with a real-world analogy?', 'votes': 5},
    {'id': '4', 'author': 'Zaid A.', 'avatar': 'Z', 'text': 'Why does Java not support multiple inheritance with classes but allows it with interfaces?', 'votes': 4},
  ],
  'leaders': [
    {'name': 'Omar', 'av': 'OK', 'xp': 1500, 'cards': 2, 'streak': 7, 'rank': 1},
    {'name': 'Sarah', 'av': 'SM', 'xp': 1200, 'cards': 1, 'streak': 5, 'rank': 2},
    {'name': 'Zaid', 'av': 'ZA', 'xp': 1150, 'cards': 1, 'streak': 4, 'rank': 3},
    {'name': 'Layla', 'av': 'LA', 'xp': 950, 'cards': 1, 'streak': 3, 'rank': 4, 'me': true},
  ],
  'rsvp_count': 12,
};

void main() async {
  var server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('Realtime server running on ws://${server.address.host}:${server.port}');

  await for (HttpRequest request in server) {
    if (WebSocketTransformer.isUpgradeRequest(request)) {
      WebSocket socket = await WebSocketTransformer.upgrade(request);
      _clients.add(socket);
      
      // Send initial state
      socket.add(jsonEncode({'type': 'init', 'state': state}));

      socket.listen(
        (message) {
          try {
            var data = jsonDecode(message);
            if (data['type'] == 'ask') {
              var q = data['payload'];
              state['questions'].insert(0, q);
              _broadcast({'type': 'update_questions', 'payload': state['questions']});
            } else if (data['type'] == 'vote') {
              var id = data['payload']['id'];
              var delta = data['payload']['delta'];
              for (var q in state['questions']) {
                if (q['id'] == id) {
                  q['votes'] = (q['votes'] as int) + (delta as int);
                  break;
                }
              }
              (state['questions'] as List).sort((a, b) => (b['votes'] as int).compareTo(a['votes'] as int));
              _broadcast({'type': 'update_questions', 'payload': state['questions']});
            } else if (data['type'] == 'rsvp') {
              var delta = data['payload'] ? 1 : -1;
              state['rsvp_count'] = (state['rsvp_count'] as int) + delta;
              _broadcast({'type': 'update_rsvp', 'payload': state['rsvp_count']});
            }
          } catch (e) {
            print('Error parsing message: $e');
          }
        },
        onDone: () => _clients.remove(socket),
        onError: (_) => _clients.remove(socket),
      );
    } else {
      request.response
        ..statusCode = HttpStatus.forbidden
        ..write('WebSocket connections only')
        ..close();
    }
  }
}

void _broadcast(Map<String, dynamic> data) {
  var message = jsonEncode(data);
  for (var client in _clients) {
    client.add(message);
  }
}
