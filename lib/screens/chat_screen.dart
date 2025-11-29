import 'package:flutter/material.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId, receiverName;
  ChatScreen({required this.receiverId, required this.receiverName});
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  List<dynamic> msgs = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    SocketService.socket?.on('receive_message', (d) {
      if(mounted) setState(() => msgs.add({'text': d['message'], 'isMe': false}));
    });
  }

  void _loadHistory() async {
    final history = await ApiService.getMessages(widget.receiverId);
    setState(() => msgs = history.map((m) => {
      'text': m['text'],
      'isMe': m['sender'] != widget.receiverId // If sender is not other person, it's me
    }).toList());
  }

  void _send() {
    if (_ctrl.text.isEmpty) return;
    SocketService.sendMessage(widget.receiverId, _ctrl.text);
    setState(() => msgs.add({'text': _ctrl.text, 'isMe': true}));
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.receiverName)),
      body: Column(children: [
        Expanded(child: ListView.builder(
            itemCount: msgs.length,
            itemBuilder: (c, i) {
              final isMe = msgs[i]['isMe'];
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.all(8),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: isMe ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(10)
                  ),
                  child: Text(msgs[i]['text'], style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                ),
              );
            }
        )),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(children: [
            Expanded(child: TextField(controller: _ctrl)),
            IconButton(icon: Icon(Icons.send), onPressed: _send)
          ]),
        )
      ]),
    );
  }
}

