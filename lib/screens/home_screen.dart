import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import 'upload_screen.dart';
import 'upload_story_screen.dart';
import 'search_screen.dart';
import 'chat_list_screen.dart'; // NEW
import 'comments_screen.dart'; // NEW

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<dynamic>>? _postsFuture;
  Future<List<dynamic>>? _storiesFuture;
  String? _myUserId;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
    SocketService.connect();
    _refresh();
  }

  void _loadUser() async {
    final id = await ApiService.getUserId();
    setState(() => _myUserId = id);
  }

  void _refresh() {
    setState(() {
      _postsFuture = ApiService.getFeed();
      _storiesFuture = ApiService.getStories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Instagram", style: TextStyle(color: Colors.black, fontFamily: 'cursive', fontSize: 32)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(FontAwesomeIcons.facebookMessenger, color: Colors.black),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatListScreen())),
          ),
        ],
      ),
      body: _currentIndex == 0 ? RefreshIndicator(onRefresh: () async => _refresh(), child: SingleChildScrollView(
        child: Column(children: [_buildStories(), Divider(height: 1), _buildFeed()]),
      )) : Center(child: Text("Page $_currentIndex")),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (i) {
          if (i == 2) Navigator.push(context, MaterialPageRoute(builder: (_) => UploadScreen()));
          else if (i == 1) Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen()));
          else setState(() => _currentIndex = i);
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }

  Widget _buildStories() {
    return Container(
      height: 100,
      child: FutureBuilder<List<dynamic>>(
        future: _storiesFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Container();
          final stories = snapshot.data!;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: stories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return _addStoryBtn();
              final story = stories[index - 1];
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.red, width: 2)),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage: (story['user']['profilePic'] != null && story['user']['profilePic'] != "")
                            ? NetworkImage(story['user']['profilePic'])
                            : null,
                        child: (story['user']['profilePic'] == null || story['user']['profilePic'] == "")
                            ? Icon(Icons.person) : null,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(story['user']['username'] ?? "User", style: TextStyle(fontSize: 11)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _addStoryBtn() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UploadStoryScreen())),
        child: Column(
          children: [
            Stack(alignment: Alignment.bottomRight, children: [
              CircleAvatar(radius: 32, backgroundColor: Colors.grey[200], child: Icon(Icons.person, color: Colors.grey)),
              CircleAvatar(radius: 10, backgroundColor: Colors.blue, child: Icon(Icons.add, size: 15, color: Colors.white)),
            ]),
            SizedBox(height: 6),
            Text("Your Story", style: TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeed() {
    return FutureBuilder<List<dynamic>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
        final posts = snapshot.data!;
        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return PostItem(post: posts[index], currentUserId: _myUserId);
          },
        );
      },
    );
  }
}

class PostItem extends StatefulWidget {
  final Map post;
  final String? currentUserId;
  PostItem({required this.post, this.currentUserId});

  @override
  _PostItemState createState() => _PostItemState();
}

class _PostItemState extends State<PostItem> {
  late bool isLiked;
  late int likeCount;

  @override
  void initState() {
    super.initState();
    List likes = widget.post['likes'] ?? [];
    isLiked = widget.currentUserId != null && likes.contains(widget.currentUserId);
    likeCount = likes.length;
  }

  void _toggleLike() async {
    setState(() {
      isLiked = !isLiked;
      likeCount += isLiked ? 1 : -1;
    });
    await ApiService.toggleLike(widget.post['_id']);
  }

  @override
  Widget build(BuildContext context) {
    String pfp = widget.post['user']['profilePic'] ?? "";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundImage: (pfp != "") ? NetworkImage(pfp) : null,
            child: (pfp == "") ? Icon(Icons.person) : null,
          ),
          title: Text(widget.post['user']['username'] ?? "User", style: TextStyle(fontWeight: FontWeight.bold)),
          trailing: Icon(Icons.more_vert),
        ),
        CachedNetworkImage(
          imageUrl: widget.post['mediaUrl'],
          height: 400, width: double.infinity, fit: BoxFit.cover,
          placeholder: (c, u) => Container(color: Colors.grey[200]),
          errorWidget: (c, u, e) => Icon(Icons.error),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              IconButton(
                icon: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.red : Colors.black),
                onPressed: _toggleLike,
              ),
              IconButton(
                icon: Icon(FontAwesomeIcons.comment),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CommentsScreen(post: widget.post))),
              ),
              SizedBox(width: 15),
              Icon(FontAwesomeIcons.paperPlane, size: 22),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text("${likeCount} likes", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: Colors.black),
              children: [
                TextSpan(text: widget.post['user']['username'] ?? "User", style: TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: "  ${widget.post['caption'] ?? ""}"),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
      ],
    );

  }
}