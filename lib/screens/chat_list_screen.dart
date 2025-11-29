import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  Future<List<dynamic>>? _following;

  @override
  void initState() {
    super.initState();
    _following = ApiService.getFollowing();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Messages"), backgroundColor: Colors.white, foregroundColor: Colors.black),
      body: FutureBuilder<List<dynamic>>(
        future: _following,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          if (snapshot.data!.isEmpty) return Center(child: Text("Follow someone to chat!"));

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final user = snapshot.data![index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: (user['profilePic'] != "") ? NetworkImage(user['profilePic']) : null,
                  child: (user['profilePic'] == "") ? Icon(Icons.person) : null,
                ),
                title: Text(user['username']),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(receiverId: user['_id'], receiverName: user['username']))),
              );
            },
          );
        },
      ),
    );
  }
}
