import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  WebSocketChannel? _channel;
  
  // Data streams
  final StreamController<List<dynamic>> _questionsController = StreamController<List<dynamic>>.broadcast();
  final StreamController<List<dynamic>> _leadersController = StreamController<List<dynamic>>.broadcast();
  final StreamController<int> _rsvpController = StreamController<int>.broadcast();

  Stream<List<dynamic>> get questionsStream => _questionsController.stream;
  Stream<List<dynamic>> get leadersStream => _leadersController.stream;
  Stream<int> get rsvpStream => _rsvpController.stream;

  // Local caching to immediately provide data to new listeners
  List<dynamic> currentQuestions = [];
  List<dynamic> currentLeaders = [];
  int currentRsvp = 0;

  void connect(String ipAddress) {
    if (_channel != null) return;
    try {
      _channel = WebSocketChannel.connect(Uri.parse('ws://$ipAddress:8080'));
      _channel!.stream.listen(
        (message) {
          try {
            var data = jsonDecode(message);
            if (data['type'] == 'init') {
              currentQuestions = data['state']['questions'];
              currentLeaders = data['state']['leaders'];
              currentRsvp = data['state']['rsvp_count'];
              
              _questionsController.add(currentQuestions);
              _leadersController.add(currentLeaders);
              _rsvpController.add(currentRsvp);
            } else if (data['type'] == 'update_questions') {
              currentQuestions = data['payload'];
              _questionsController.add(currentQuestions);
            } else if (data['type'] == 'update_rsvp') {
              currentRsvp = data['payload'];
              _rsvpController.add(currentRsvp);
            }
          } catch (e) {
            print('Error parsing real-time message: $e');
          }
        },
        onDone: () {
          print('WebSocket closed');
          _channel = null;
        },
        onError: (error) {
          print('WebSocket error: $error');
          _channel = null;
        },
      );
    } catch (e) {
      print('WebSocket connection error: $e');
    }
  }

  void askQuestion(String text) {
    if (_channel == null) return;
    var q = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'author': 'You',
      'avatar': 'YO',
      'text': text,
      'votes': 1,
      'voted': true,
    };
    _channel!.sink.add(jsonEncode({
      'type': 'ask',
      'payload': q
    }));
  }

  void vote(String id, int delta) {
    if (_channel == null) return;
    _channel!.sink.add(jsonEncode({
      'type': 'vote',
      'payload': {'id': id, 'delta': delta}
    }));
  }

  void toggleRsvp(bool rsvpStatus) {
    if (_channel == null) return;
    _channel!.sink.add(jsonEncode({
      'type': 'rsvp',
      'payload': rsvpStatus
    }));
  }
}
