import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'chat_screen.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  List<dynamic> _results = [];
  String? _myId;

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  void _loadMe() async {
    _myId = await ApiService.getUserId();
  }

  void _search(String q) async {
    if (q.isEmpty) { setState(() => _results = []); return; }
    List<dynamic> users = await ApiService.searchUsers(q);
    setState(() => _results = users);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(controller: _ctrl, decoration: InputDecoration(hintText: "Search", border: InputBorder.none), onChanged: _search),
        backgroundColor: Colors.white, foregroundColor: Colors.black,
      ),
      body: ListView.builder(
        itemCount: _results.length,
        itemBuilder: (context, index) {
          final user = _results[index];
          final isFollowing = (user['followers'] as List).contains(_myId);

          return ListTile(
            leading: CircleAvatar(
              backgroundImage: (user['profilePic'] != "") ? NetworkImage(user['profilePic']) : null,
              child: (user['profilePic'] == "") ? Icon(Icons.person) : null,
            ),
            title: Text(user['username']),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowing ? Colors.grey : Colors.blue,
              ),
              child: Text(isFollowing ? "Following" : "Follow"),
              onPressed: () async {
                await ApiService.followUser(user['_id']);
                _search(_ctrl.text); // Refresh list to update button
              },
            ),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(receiverId: user['_id'], receiverName: user['username']))),
          );
        },
      ),
    );
  }
}
