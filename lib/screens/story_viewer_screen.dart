import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'dart:async';

class StoryViewerScreen extends StatefulWidget {
  final List<dynamic> stories;
  final int initialIndex;

  StoryViewerScreen({required this.stories, this.initialIndex = 0});

  @override
  _StoryViewerScreenState createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late AnimationController _progressController;
  VideoPlayerController? _videoController;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _progressController = AnimationController(vsync: this, duration: Duration(seconds: 40));
    _loadStory();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _videoController?.dispose();
    _progressTimer?.cancel();
    super.dispose();
  }

  void _loadStory() {
    _progressController.reset();
    _videoController?.dispose();
    _videoController = null;

    final story = widget.stories[_currentIndex];

    if (story['mediaType'] == 'video') {
      _videoController = VideoPlayerController.network(story['mediaUrl'])
        ..initialize().then((_) {
          if (mounted) {
            setState(() {});
            _videoController!.play();
            _progressController.duration = _videoController!.value.duration;
            _progressController.forward();
          }
        });
    } else {
      _progressController.duration = Duration(seconds: 40);
      _progressController.forward();
    }

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });
  }

  void _nextStory() {
    if (_currentIndex < widget.stories.length - 1) {
      setState(() => _currentIndex++);
      _loadStory();
    } else {
      Navigator.pop(context);
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _loadStory();
    }
  }

  void _pauseStory() {
    _progressController.stop();
    _videoController?.pause();
  }

  void _resumeStory() {
    _progressController.forward();
    _videoController?.play();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_currentIndex];
    final user = story['user'];

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapDown: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.globalPosition.dx < width / 3) {
            _previousStory();
          } else if (details.globalPosition.dx > 2 * width / 3) {
            _nextStory();
          }
        },
        onLongPressStart: (_) => _pauseStory(),
        onLongPressEnd: (_) => _resumeStory(),
        child: Stack(
          children: [
            // Story content
            Center(
              child: story['mediaType'] == 'video' && _videoController != null && _videoController!.value.isInitialized
                  ? AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              )
                  : CachedNetworkImage(
                imageUrl: story['mediaUrl'],
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
                placeholder: (c, u) => Center(child: CircularProgressIndicator(color: Colors.white)),
                errorWidget: (c, u, e) => Icon(Icons.error, color: Colors.white, size: 50),
              ),
            ),

            // Progress bars
            Positioned(
              top: 40,
              left: 8,
              right: 8,
              child: Row(
                children: List.generate(
                  widget.stories.length,
                      (index) => Expanded(
                    child: Container(
                      height: 3,
                      margin: EdgeInsets.symmetric(horizontal: 2),
                      child: LinearProgressIndicator(
                        value: index == _currentIndex
                            ? _progressController.value
                            : index < _currentIndex
                            ? 1.0
                            : 0.0,
                        backgroundColor: Colors.white30,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Header
            Positioned(
              top: 60,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: (user['profilePic'] != null && user['profilePic'] != "")
                        ? NetworkImage(user['profilePic'])
                        : null,
                    backgroundColor: Colors.white30,
                    child: (user['profilePic'] == null || user['profilePic'] == "")
                        ? Icon(Icons.person, size: 20, color: Colors.white)
                        : null,
                  ),
                  SizedBox(width: 10),
                  Text(
                    user['username'] ?? "User",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}