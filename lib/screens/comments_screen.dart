import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CommentsScreen extends StatefulWidget {
  final Map post;
  CommentsScreen({required this.post});

  @override
  _CommentsScreenState createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final _ctrl = TextEditingController();
  List<dynamic> comments = [];

  @override
  void initState() {
    super.initState();
    comments = widget.post['comments'] ?? [];
  }

  void _post() async {
    if (_ctrl.text.isEmpty) return;
    await ApiService.postComment(widget.post['_id'], _ctrl.text);
    _ctrl.clear();
    // Refresh (simplified, ideally re-fetch post)
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Comments"), backgroundColor: Colors.white, foregroundColor: Colors.black),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: comments.length,
              itemBuilder: (c, i) {
                final com = comments[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: (com['user']['profilePic'] != null && com['user']['profilePic'] != "")
                        ? NetworkImage(com['user']['profilePic']) : null,
                    child: (com['user']['profilePic'] == null) ? Icon(Icons.person) : null,
                  ),
                  title: Text(com['user']['username'] ?? "User", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(com['text']),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(children: [
              Expanded(child: TextField(controller: _ctrl, decoration: InputDecoration(hintText: "Add a comment..."))),
              IconButton(icon: Icon(Icons.send, color: Colors.blue), onPressed: _post)
            ]),
          )
        ],
      ),
    );
  }
}
