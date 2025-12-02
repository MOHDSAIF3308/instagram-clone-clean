import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import 'upload_screen.dart';
import 'upload_story_screen.dart';
import 'search_screen.dart';
import 'chat_list_screen.dart';
import 'comments_screen.dart';
import 'reels_screen.dart';
import 'profile_screen.dart';
import 'story_viewer_screen.dart';
import 'user_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<dynamic>>? _postsFuture;
  Future<List<dynamic>>? _storiesFuture;
  Future<List<dynamic>>? _suggestedUsersFuture;
  String? _myUserId;
  int _currentIndex = 0;

  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadUser();
    SocketService.connect();
    _refresh();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _loadUser() async {
    final id = await ApiService.getUserId();
    setState(() => _myUserId = id);
  }

  void _refresh() {
    setState(() {
      _postsFuture = ApiService.getFeed();
      _storiesFuture = ApiService.getStories();
      _suggestedUsersFuture = ApiService.getSuggestedUsers();
    });
  }

  void _onTabTapped(int index) {
    if (index == 2) {
      // Upload
      Navigator.push(context, MaterialPageRoute(builder: (_) => UploadScreen())).then((_) => _refresh());
    } else {
      setState(() => _currentIndex = index);
      _pageController.jumpToPage(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _currentIndex == 0 ? _buildAppBar() : null,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (index != 2) setState(() => _currentIndex = index);
        },
        children: [
          _buildHomePage(),
          SearchScreen(),
          Container(), // Placeholder for upload
          ReelsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      title: Image.asset(
        'assets/instagram_logo.png',
        height: 35,
        errorBuilder: (context, error, stackTrace) {
          return Text(
            'Instagram',
            style: TextStyle(
              fontFamily: 'Billabong',
              fontSize: 32,
              color: Colors.white,
            ),
          );
        },
      ),
      actions: [
        IconButton(
          icon: Icon(FontAwesomeIcons.heart, color: Colors.white, size: 24),
          onPressed: () {
            // Navigate to activity/notifications
          },
        ),
        IconButton(
          icon: Icon(FontAwesomeIcons.facebookMessenger, color: Colors.white, size: 24),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatListScreen())),
        ),
      ],
    );
  }

  Widget _buildHomePage() {
    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      color: Color(0xFFE1306C),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildStories()),
          SliverToBoxAdapter(child: Divider(height: 1, color: Color(0xFF262626))),
          _buildFeed(),
          SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(child: _buildSuggestedUsers()),
          SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildStories() {
    return Container(
      height: 110,
      color: Colors.black,
      child: FutureBuilder<List<dynamic>>(
        future: _storiesFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Color(0xFFE1306C)));

          final stories = snapshot.data!;
          // Group stories by user
          final Map<String, List<dynamic>> groupedStories = {};
          for (var story in stories) {
            final userId = story['user']['_id'];
            if (!groupedStories.containsKey(userId)) {
              groupedStories[userId] = [];
            }
            groupedStories[userId]!.add(story);
          }

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemCount: groupedStories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return _addStoryBtn();

              final userStories = groupedStories.values.elementAt(index - 1);
              final user = userStories.first['user'];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StoryViewerScreen(
                        stories: userStories,
                        initialIndex: 0,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFF58529), Color(0xFFDD2A7B), Color(0xFF8134AF)],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                        ),
                        padding: EdgeInsets.all(3),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black,
                          ),
                          padding: EdgeInsets.all(3),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundImage: (user['profilePic'] != null && user['profilePic'] != "")
                                ? NetworkImage(user['profilePic'])
                                : null,
                            backgroundColor: Color(0xFF262626),
                            child: (user['profilePic'] == null || user['profilePic'] == "")
                                ? Icon(Icons.person, color: Colors.white54, size: 30)
                                : null,
                          ),
                        ),
                      ),
                      SizedBox(height: 4),
                      SizedBox(
                        width: 70,
                        child: Text(
                          user['username'] ?? "User",
                          style: TextStyle(fontSize: 12, color: Colors.white),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UploadStoryScreen())).then((_) => _refresh()),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF262626),
                  ),
                  child: Icon(Icons.person, color: Colors.white54, size: 35),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF0095F6),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Icon(Icons.add, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text("Your Story", style: TextStyle(fontSize: 12, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeed() {
    return FutureBuilder<List<dynamic>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: Color(0xFFE1306C)),
              ),
            ),
          );
        }

        final posts = snapshot.data!;
        if (posts.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(FontAwesomeIcons.images, size: 64, color: Color(0xFF262626)),
                    SizedBox(height: 16),
                    Text(
                      "No posts yet",
                      style: TextStyle(color: Colors.white54, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, index) => PostItem(post: posts[index], currentUserId: _myUserId),
            childCount: posts.length,
          ),
        );
      },
    );
  }

  Widget _buildSuggestedUsers() {
    return FutureBuilder<List<dynamic>>(
      future: _suggestedUsersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return SizedBox.shrink();

        final users = snapshot.data!.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Suggestions For You",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...users.map((user) => _buildSuggestedUserItem(user)).toList(),
          ],
        );
      },
    );
  }

  Widget _buildSuggestedUserItem(Map user) {
    final isFollowing = (user['followers'] as List?)?.contains(_myUserId) ?? false;

    return GestureDetector(
      onTap: () {
        // Navigate to user profile
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserProfileScreen(
              userId: user['_id'],
              username: user['username'],
            ),
          ),
        ).then((_) => _refresh());
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: (user['profilePic'] != null && user['profilePic'] != "")
                  ? NetworkImage(user['profilePic'])
                  : null,
              backgroundColor: Color(0xFF262626),
              child: (user['profilePic'] == null || user['profilePic'] == "")
                  ? Icon(Icons.person, color: Colors.white54)
                  : null,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['username'] ?? "User",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "Suggested for you",
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                await ApiService.followUser(user['_id']);
                _refresh();
              },
              child: Text(
                isFollowing ? "Following" : "Follow",
                style: TextStyle(
                  color: isFollowing ? Colors.white : Color(0xFF0095F6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Color(0xFF262626), width: 0.5)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex == 2 ? 0 : _currentIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        backgroundColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        elevation: 0,
        onTap: _onTabTapped,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home, size: 28), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search, size: 28), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined, size: 28), label: ''),
          BottomNavigationBarItem(icon: Icon(FontAwesomeIcons.film, size: 24), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline, size: 28), label: ''),
        ],
      ),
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

class _PostItemState extends State<PostItem> with SingleTickerProviderStateMixin {
  late bool isLiked;
  late int likeCount;
  late AnimationController _likeAnimationController;
  late Animation<double> _likeAnimation;

  @override
  void initState() {
    super.initState();
    List likes = widget.post['likes'] ?? [];
    isLiked = widget.currentUserId != null && likes.contains(widget.currentUserId);
    likeCount = likes.length;

    _likeAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );
    _likeAnimation = CurvedAnimation(parent: _likeAnimationController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    super.dispose();
  }

  void _toggleLike() async {
    setState(() {
      isLiked = !isLiked;
      likeCount += isLiked ? 1 : -1;
    });

    if (isLiked) {
      _likeAnimationController.forward().then((_) => _likeAnimationController.reverse());
    }

    await ApiService.toggleLike(widget.post['_id']);
  }

  @override
  Widget build(BuildContext context) {
    String pfp = widget.post['user']['profilePic'] ?? "";
    String username = widget.post['user']['username'] ?? "User";

    return Container(
      color: Colors.black,
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    // Navigate to user profile
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserProfileScreen(
                          userId: widget.post['user']['_id'],
                          username: username,
                        ),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    radius: 16,
                    backgroundImage: (pfp != "") ? NetworkImage(pfp) : null,
                    backgroundColor: Color(0xFF262626),
                    child: (pfp == "") ? Icon(Icons.person, size: 18, color: Colors.white54) : null,
                  ),
                ),
                SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    // Navigate to user profile
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserProfileScreen(
                          userId: widget.post['user']['_id'],
                          username: username,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    username,
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
                Spacer(),
                Icon(Icons.more_vert, color: Colors.white),
              ],
            ),
          ),

          // Image
          GestureDetector(
            onDoubleTap: () {
              if (!isLiked) _toggleLike();
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                CachedNetworkImage(
                  imageUrl: widget.post['mediaUrl'],
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (c, u) => Container(
                    height: 400,
                    color: Color(0xFF262626),
                    child: Center(child: CircularProgressIndicator(color: Color(0xFFE1306C))),
                  ),
                  errorWidget: (c, u, e) => Container(
                    height: 400,
                    color: Color(0xFF262626),
                    child: Icon(Icons.error, color: Colors.white54),
                  ),
                ),
                ScaleTransition(
                  scale: _likeAnimation,
                  child: Icon(
                    Icons.favorite,
                    size: 100,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? Color(0xFFED4956) : Colors.white, size: 28),
                  onPressed: _toggleLike,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
                SizedBox(width: 16),
                IconButton(
                  icon: Icon(FontAwesomeIcons.comment, color: Colors.white, size: 24),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CommentsScreen(post: widget.post)),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
                SizedBox(width: 16),
                Icon(FontAwesomeIcons.paperPlane, size: 24, color: Colors.white),
                Spacer(),
                Icon(FontAwesomeIcons.bookmark, size: 24, color: Colors.white),
              ],
            ),
          ),

          // Likes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "$likeCount ${likeCount == 1 ? 'like' : 'likes'}",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),

          // Caption
          if (widget.post['caption'] != null && widget.post['caption'].toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.white),
                  children: [
                    TextSpan(
                      text: "$username ",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: widget.post['caption']),
                  ],
                ),
              ),
            ),

          // View comments
          if ((widget.post['comments'] as List?)?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CommentsScreen(post: widget.post)),
                ),
                child: Text(
                  "View all ${widget.post['comments'].length} comments",
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}