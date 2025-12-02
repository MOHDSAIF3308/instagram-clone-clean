import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import 'user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  List<dynamic> _explorePosts = [];
  bool _isSearching = false;
  String? _myId;

  @override
  void initState() {
    super.initState();
    _loadMe();
    _loadExplorePosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadMe() async {
    _myId = await ApiService.getUserId();
  }

  void _loadExplorePosts() async {
    final posts = await ApiService.getFeed();
    if (mounted) {
      setState(() => _explorePosts = posts);
    }
  }

  void _search(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    List<dynamic> users = await ApiService.searchUsers(query);
    if (mounted) {
      setState(() => _searchResults = users);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: _isSearching ? _buildSearchResults() : _buildExploreGrid(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        onChanged: _search,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search',
          hintStyle: TextStyle(color: Colors.white54),
          prefixIcon: Icon(Icons.search, color: Colors.white54),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear, color: Colors.white54),
            onPressed: () {
              _searchController.clear();
              _search('');
            },
          )
              : null,
          filled: true,
          fillColor: Color(0xFF262626),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Text(
          'No users found',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        final isFollowing = (user['followers'] as List).contains(_myId);

        return ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            radius: 24,
            backgroundImage: (user['profilePic'] != null && user['profilePic'] != "")
                ? NetworkImage(user['profilePic'])
                : null,
            backgroundColor: Color(0xFF262626),
            child: (user['profilePic'] == null || user['profilePic'] == "")
                ? Icon(Icons.person, color: Colors.white54)
                : null,
          ),
          title: Text(
            user['username'] ?? 'User',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Instagram user',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          trailing: SizedBox(
            width: 100,
            height: 32,
            child: OutlinedButton(
              onPressed: () async {
                await ApiService.followUser(user['_id']);
                _search(_searchController.text);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: isFollowing ? Colors.white : Color(0xFF0095F6),
                backgroundColor: isFollowing ? Color(0xFF262626) : Color(0xFF0095F6),
                side: BorderSide(
                  color: isFollowing ? Color(0xFF363636) : Colors.transparent,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                isFollowing ? 'Following' : 'Follow',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          onTap: () {
            // Navigate to user profile instead of chat
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserProfileScreen(
                  userId: user['_id'],
                  username: user['username'],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExploreGrid() {
    if (_explorePosts.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: Color(0xFFE1306C)),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(1),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1,
        mainAxisSpacing: 1,
      ),
      itemCount: _explorePosts.length,
      itemBuilder: (context, index) {
        final post = _explorePosts[index];

        return GestureDetector(
          onTap: () {
            // Open post detail
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: post['mediaUrl'],
                fit: BoxFit.cover,
                placeholder: (c, u) => Container(
                  color: Color(0xFF262626),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE1306C),
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (c, u, e) => Container(
                  color: Color(0xFF262626),
                  child: Icon(Icons.error, color: Colors.white54),
                ),
              ),

              // Video indicator
              if (post['mediaType'] == 'video')
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.videocam,
                    color: Colors.white,
                    size: 20,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
                  ),
                ),

              // Multiple images indicator (if applicable)
              // Positioned(
              //   top: 8,
              //   right: 8,
              //   child: Icon(
              //     Icons.collections,
              //     color: Colors.white,
              //     size: 20,
              //     shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
              //   ),
              // ),
            ],
          ),
        );
      },
    );
  }
}