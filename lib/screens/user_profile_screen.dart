import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import 'chat_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  final String username;

  UserProfileScreen({required this.userId, required this.username});

  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Future<Map<String, dynamic>?>? _profileFuture;
  Future<List<dynamic>>? _postsFuture;
  String? _myUserId;
  bool _isFollowing = false;
  bool _isLoading = false;
  int _followersCount = 0;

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
    _myUserId = await ApiService.getUserId();

    setState(() {
      _profileFuture = ApiService.getUserProfile(widget.userId);
      _postsFuture = ApiService.getFeed();
    });

    final profile = await ApiService.getUserProfile(widget.userId);
    if (profile != null && mounted) {
      setState(() {
        _followersCount = (profile['followers'] as List?)?.length ?? 0;
        _isFollowing = (profile['followers'] as List?)?.contains(_myUserId) ?? false;
      });
    }
  }

  void _toggleFollow() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _isFollowing = !_isFollowing;
      _followersCount += _isFollowing ? 1 : -1;
    });

    await ApiService.followUser(widget.userId);

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.username,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              _showMoreOptions();
            },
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Color(0xFF262626)),
                  SizedBox(height: 16),
                  Text(
                    'Failed to load profile',
                    style: TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final profile = snapshot.data!;
          return _buildProfileContent(profile);
        },
      ),
    );
  }

  Widget _buildProfileContent(Map profile) {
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
                    // Profile picture with story ring
                    Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFF58529), Color(0xFFDD2A7B), Color(0xFF8134AF)],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black,
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundImage: (profilePic != "") ? CachedNetworkImageProvider(profilePic) : null,
                          backgroundColor: Color(0xFF262626),
                          child: (profilePic == "") ? Icon(Icons.person, size: 40, color: Colors.white54) : null,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatColumn('0', 'Posts'),
                          _buildStatColumn(_followersCount.toString(), 'Followers'),
                          _buildStatColumn(following.toString(), 'Following'),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),

                // Username
                Text(
                  profile['username'] ?? 'User',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _toggleFollow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isFollowing ? Color(0xFF262626) : Color(0xFF0095F6),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: _isFollowing
                                ? BorderSide(color: Color(0xFF363636))
                                : BorderSide.none,
                          ),
                          padding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        child: _isLoading
                            ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(
                          _isFollowing ? 'Following' : 'Follow',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                receiverId: widget.userId,
                                receiverName: widget.username,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF262626),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Color(0xFF363636)),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        child: Text(
                          'Message',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF262626),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFF363636)),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.person_add_outlined, color: Colors.white, size: 20),
                        onPressed: () {
                          // Add to close friends / suggest
                        },
                        padding: EdgeInsets.all(8),
                        constraints: BoxConstraints(),
                      ),
                    ),
                  ],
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
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.videocam_off_outlined, size: 64, color: Color(0xFF262626)),
                    SizedBox(height: 16),
                    Text('No Videos', style: TextStyle(color: Colors.white54)),
                  ],
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_pin_outlined, size: 64, color: Color(0xFF262626)),
                    SizedBox(height: 16),
                    Text('No Tags', style: TextStyle(color: Colors.white54)),
                  ],
                ),
              ),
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
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: Color(0xFFE1306C)));
        }

        final posts = snapshot.data!.where((post) => post['user']['_id'] == widget.userId).toList();

        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt_outlined, size: 64, color: Color(0xFF262626)),
                SizedBox(height: 16),
                Text('No Posts Yet', style: TextStyle(color: Colors.white54, fontSize: 18)),
              ],
            ),
          );
        }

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
            );
          },
        );
      },
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF262626),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.link, color: Colors.white),
                title: Text('Copy Profile URL', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  // Copy profile URL
                },
              ),
              ListTile(
                leading: Icon(Icons.share, color: Colors.white),
                title: Text('Share this Profile', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  // Share profile
                },
              ),
              ListTile(
                leading: Icon(Icons.qr_code, color: Colors.white),
                title: Text('QR Code', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  // Show QR code
                },
              ),
              Divider(color: Color(0xFF363636), height: 1),
              ListTile(
                leading: Icon(Icons.block, color: Colors.red),
                title: Text('Block', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  // Block user
                },
              ),
              ListTile(
                leading: Icon(Icons.report, color: Colors.red),
                title: Text('Report', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  // Report user
                },
              ),
            ],
          ),
        );
      },
    );
  }
}