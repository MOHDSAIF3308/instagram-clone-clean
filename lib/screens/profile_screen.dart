import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Future<Map<String, dynamic>?>? _profileFuture;
  Future<List<dynamic>>? _postsFuture;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProfile();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadProfile() async {
    _userId = await ApiService.getUserId();
    if (_userId != null) {
      setState(() {
        _profileFuture = ApiService.getUserProfile(_userId!);
        _postsFuture = ApiService.getFeed();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: FutureBuilder<Map<String, dynamic>?>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data != null) {
              return Text(
                snapshot.data!['username'] ?? 'Profile',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              );
            }
            return Text('Profile', style: TextStyle(color: Colors.white));
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_box_outlined, color: Colors.white),
            onPressed: () {},
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.menu, color: Colors.white),
            color: Color(0xFF262626),
            onSelected: (value) {
              if (value == 'logout') {
                Provider.of<AuthProvider>(context, listen: false).logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'settings',
                child: Text('Settings', style: TextStyle(color: Colors.white)),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Text('Log Out', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Color(0xFFE1306C)));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Text('Failed to load profile', style: TextStyle(color: Colors.white)),
            );
          }

          final profile = snapshot.data!;
          return _buildProfileContent(profile);
        },
      ),
    );
  }

  Widget _buildProfileContent(Map profile) {
    final followers = (profile['followers'] as List?)?.length ?? 0;
    final following = (profile['following'] as List?)?.length ?? 0;
    final profilePic = profile['profilePic'] ?? "";

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: (profilePic != "") ? NetworkImage(profilePic) : null,
                      backgroundColor: Color(0xFF262626),
                      child: (profilePic == "") ? Icon(Icons.person, size: 40, color: Colors.white54) : null,
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatColumn('0', 'Posts'),
                          _buildStatColumn(followers.toString(), 'Followers'),
                          _buildStatColumn(following.toString(), 'Following'),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // Name and bio
                Text(
                  profile['username'] ?? 'User',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 16),

                // Edit profile button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      // Edit profile
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Color(0xFF363636)),
                      backgroundColor: Color(0xFF262626),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('Edit Profile'),
                  ),
                ),
                SizedBox(height: 16),

                // Tab bar
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white54,
                  tabs: [
                    Tab(icon: Icon(Icons.grid_on)),
                    Tab(icon: Icon(Icons.video_collection_outlined)),
                    Tab(icon: Icon(Icons.person_pin_outlined)),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Tab content
        SliverFillRemaining(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPostsGrid(),
              Center(child: Text('No videos', style: TextStyle(color: Colors.white54))),
              Center(child: Text('No tags', style: TextStyle(color: Colors.white54))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildPostsGrid() {
    return FutureBuilder<List<dynamic>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt_outlined, size: 64, color: Color(0xFF262626)),
                SizedBox(height: 16),
                Text('No Posts Yet', style: TextStyle(color: Colors.white, fontSize: 18)),
              ],
            ),
          );
        }

        final posts = snapshot.data!.where((post) => post['user']['_id'] == _userId).toList();

        return GridView.builder(
          padding: EdgeInsets.all(2),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return CachedNetworkImage(
              imageUrl: posts[index]['mediaUrl'],
              fit: BoxFit.cover,
              placeholder: (c, u) => Container(color: Color(0xFF262626)),
              errorWidget: (c, u, e) => Container(
                color: Color(0xFF262626),
                child: Icon(Icons.error, color: Colors.white54),
              ),
            );
          },
        );
      },
    );
  }
}