import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class SocketService {
  static IO.Socket? socket;

  static Future<void> connect() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');

    if (userId == null) return;

    // Remove /api from backend URL for socket server
    final url = ApiService.baseUrl.replaceAll('/api', '');

    socket = IO.io(
      url,
      {
        'transports': ['websocket'],
        'autoConnect': false,
      },
    );

    socket!.connect();

    socket!.onConnect((_) {
      socket!.emit('join_room', userId);
    });

    socket!.onDisconnect((_) {
      // Optional: print("Socket disconnected");
    });
  }

  static Future<void> sendMessage(String receiverId, String message) async {
    if (socket == null) return;

    final prefs = await SharedPreferences.getInstance();
    final senderId = prefs.getString('userId');

    if (senderId == null) return;

    socket!.emit(
      'send_message',
      {
        'senderId': senderId,
        'receiverId': receiverId,
        'message': message,
      },
    );
  }
}
