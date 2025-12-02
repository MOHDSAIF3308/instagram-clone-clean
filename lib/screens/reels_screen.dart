import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../services/api_service.dart';
import '../models/reel_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReelsScreen extends StatefulWidget {
  @override
  _ReelsScreenState createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  List<Reel> reels = [];
  bool isLoading = true;
  PageController? _pageController;
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    _loadReels();
    _getCurrentUserId();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserId = prefs.getString('userId');
    });
  }

  Future<void> _loadReels() async {
    try {
      final data = await ApiService.getReels();
      setState(() {
        reels = data.map((json) => Reel.fromJson(json)).toList();
        isLoading = false;
      });
    } catch (e) {
      print('Error loading reels: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _handleLike(int index) async {
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login to like')),
      );
      return;
    }

    final reel = reels[index];
    final wasLiked = reel.likes.contains(currentUserId);

    setState(() {
      reels[index] = reel.copyWith(
        likes: wasLiked
            ? reel.likes.where((id) => id != currentUserId).toList()
            : [...reel.likes, currentUserId!],
      );
    });

    try {
      await ApiService.toggleLike(reel.id);
    } catch (e) {
      // Revert on error
      setState(() {
        reels[index] = reel; // Restore original
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update like')),
      );
    }
  }

  Future<void> _handleComment(int index, String text) async {
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login to comment')),
      );
      return;
    }

    if (text.trim().isEmpty) return;

    final reel = reels[index];
    final newComment = Comment(
      id: '',
      text: text.trim(),
      user: User(
        id: currentUserId!,
        username: 'You', // You might want to get actual username
        profilePic: '',
      ),
      createdAt: DateTime.now(),
    );

    setState(() {
      reels[index] = reel.copyWith(
        comments: [...reel.comments, newComment],
      );
    });

    try {
      await ApiService.postComment(reel.id, text.trim());
      // Refresh to get the actual comment with ID from server
      await _loadReels();
    } catch (e) {
      // Revert on error
      setState(() {
        reels[index] = reel;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post comment')),
      );
    }
  }

  void _showComments(BuildContext context, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black87,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CommentsSheet(
        reel: reels[index],
        onComment: (text) => _handleComment(index, text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.white))
          : reels.isEmpty
          ? Center(child: Text("No Reels yet!", style: TextStyle(color: Colors.white)))
          : PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: reels.length,
        onPageChanged: (index) {
          // Optional: pause previous video, play current
        },
        itemBuilder: (context, index) {
          return ReelItem(
            reel: reels[index],
            currentUserId: currentUserId,
            onLike: () => _handleLike(index),
            onCommentTap: () => _showComments(context, index),
          );
        },
      ),
    );
  }
}

class ReelItem extends StatefulWidget {
  final Reel reel;
  final String? currentUserId;
  final VoidCallback onLike;
  final VoidCallback onCommentTap;

  const ReelItem({
    required this.reel,
    this.currentUserId,
    required this.onLike,
    required this.onCommentTap,
  });

  @override
  _ReelItemState createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isLiked = false;
  bool _showPlayPauseOverlay = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    _isLiked = widget.currentUserId != null &&
        widget.reel.likes.contains(widget.currentUserId);
  }

  Future<void> _initializePlayer() async {
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.reel.mediaUrl),
    );
    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: true,
      showControls: false, // Completely hide all controls
      aspectRatio: _videoController!.value.aspectRatio,
      placeholder: Container(color: Colors.black),
      autoInitialize: true,
    );

    if (mounted) setState(() {});
  }

  void _togglePlayPause() {
    if (_chewieController != null) {
      if (_chewieController!.isPlaying) {
        _chewieController!.pause();
      } else {
        _chewieController!.play();
      }

      // Show overlay when pausing
      if (!_chewieController!.isPlaying) {
        setState(() {
          _showPlayPauseOverlay = true;
        });
        Future.delayed(Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _showPlayPauseOverlay = false;
            });
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLiked = widget.currentUserId != null &&
        widget.reel.likes.contains(widget.currentUserId);

    return GestureDetector(
      onTap: _togglePlayPause,
      child: Stack(
        children: [
          // Video Player
          Positioned.fill(
            child: _chewieController != null &&
                _chewieController!.videoPlayerController.value.isInitialized
                ? Chewie(controller: _chewieController!)
                : Center(child: CircularProgressIndicator(color: Colors.white)),
          ),

          // Gradient Overlay at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Play/Pause overlay
          if (_showPlayPauseOverlay)
            Positioned.fill(
              child: Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.pause,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),

          // User Info & Caption
          Positioned(
            bottom: 120,
            left: 16,
            right: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Info
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: widget.reel.user.profilePic.isNotEmpty
                          ? NetworkImage(widget.reel.user.profilePic)
                          : AssetImage('assets/default_profile.png') as ImageProvider,
                    ),
                    SizedBox(width: 10),
                    Text(
                      widget.reel.user.username,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                // Caption
                if (widget.reel.caption.isNotEmpty)
                  Text(
                    widget.reel.caption,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          // Action Buttons (Right Side)
          Positioned(
            bottom: 120,
            right: 16,
            child: Column(
              children: [
                // Like Button
                _ActionButton(
                  icon: isLiked ? Icons.favorite : Icons.favorite_border,
                  iconColor: isLiked ? Colors.red : Colors.white,
                  label: _formatCount(widget.reel.likes.length),
                  onTap: widget.onLike,
                ),
                SizedBox(height: 20),
                // Comment Button
                _ActionButton(
                  icon: Icons.comment,
                  label: _formatCount(widget.reel.comments.length),
                  onTap: widget.onCommentTap,
                ),
                SizedBox(height: 20),
                // Share Button
                _ActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  onTap: () {
                    // TODO: Implement share
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class CommentsSheet extends StatefulWidget {
  final Reel reel;
  final Function(String) onComment;

  const CommentsSheet({
    required this.reel,
    required this.onComment,
  });

  @override
  _CommentsSheetState createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Comments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Divider(color: Colors.grey.shade800),

              // Comments List
              Expanded(
                child: widget.reel.comments.isEmpty
                    ? Center(
                  child: Text(
                    'No comments yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.all(8),
                  itemCount: widget.reel.comments.length,
                  itemBuilder: (context, index) {
                    final comment = widget.reel.comments[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 20,
                          backgroundImage: comment.user.profilePic.isNotEmpty
                              ? NetworkImage(comment.user.profilePic)
                              : AssetImage('assets/default_profile.png') as ImageProvider,
                        ),
                        title: Text(
                          comment.user.username,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          comment.text,
                          style: TextStyle(color: Colors.white70),
                        ),
                        trailing: Text(
                          _timeAgo(comment.createdAt),
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Comment Input
              Container(
                padding: EdgeInsets.all(16),
                color: Colors.black,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          hintStyle: TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: IconButton(
                        icon: Icon(Icons.send, color: Colors.white),
                        onPressed: () {
                          if (_commentController.text.trim().isNotEmpty) {
                            widget.onComment(_commentController.text);
                            _commentController.clear();
                            FocusScope.of(context).unfocus();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _timeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else {
      return '${(difference.inDays / 365).floor()}y ago';
    }
  }
}