import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart'; // Add this package for reel preview
import '../services/api_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({Key? key}) : super(key: key);

  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? _file;
  File? _thumbnail; // For video preview
  final _captionController = TextEditingController();
  final _picker = ImagePicker();
  bool _isUploading = false;
  bool _isReel = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // Pick photo or video
  Future<void> _pickMedia() async {
    final XFile? pickedFile = _isReel
        ? await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 60), // Instagram limit
    )
        : await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final file = File(pickedFile.path);

      // Generate thumbnail for video
      if (_isReel) {
        final thumbnailPath = await VideoThumbnail.thumbnailFile(
          video: pickedFile.path,
          imageFormat: ImageFormat.JPEG,
          maxWidth: 300,
          quality: 80,
        );
        setState(() {
          _file = file;
          _thumbnail = thumbnailPath != null ? File(thumbnailPath) : null;
        });
      } else {
        setState(() {
          _file = file;
          _thumbnail = null;
        });
      }
    }
  }

  // Upload media (photo or reel)
  Future<void> _upload() async {
    if (_file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a photo or video")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final bool success = await ApiService.uploadMedia(
        _file!,
        _captionController.text.trim(),
        isVideo: _isReel,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Uploaded successfully!")),
        );
        Navigator.pop(context);
      } else {
        _showError("Upload failed. Please try again.");
      }
    } catch (e) {
      _showError("An error occurred: $e");
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Post"),
        centerTitle: true,
        actions: [
          if (_file != null && !_isUploading)
            TextButton(
              onPressed: _upload,
              child: const Text(
                "Share",
                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Toggle: Photo vs Reel
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildToggleButton("Photo", false),
                  const SizedBox(width: 8),
                  Switch(
                    value: _isReel,
                    activeColor: Colors.blue,
                    onChanged: (val) {
                      setState(() {
                        _isReel = val;
                        _file = null;
                        _thumbnail = null;
                        _captionController.clear();
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildToggleButton("Reel", true),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Media Preview
            GestureDetector(
              onTap: _pickMedia,
              child: Container(
                height: 380,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _file == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isReel ? Icons.video_library : Icons.add_a_photo,
                      size: 70,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isReel ? "Tap to select a video" : "Tap to select a photo",
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _isReel
                      ? Stack(
                    fit: StackFit.expand,
                    children: [
                      _thumbnail != null
                          ? Image.file(_thumbnail!, fit: BoxFit.cover)
                          : Image.file(_file!, fit: BoxFit.cover),
                      const Center(
                        child: Icon(Icons.play_circle_fill, size: 80, color: Colors.white70),
                      ),
                    ],
                  )
                      : Image.file(_file!, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Caption Field
            TextField(
              controller: _captionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Write a caption...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 24),

            // Upload Button or Loader
            SizedBox(
              width: double.infinity,
              height: 50,
              child: _isUploading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: _file == null ? null : _upload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Share", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isReel) {
    return GestureDetector(
      onTap: () => setState(() {
        _isReel = isReel;
        _file = null;
        _thumbnail = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: _isReel == isReel ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: _isReel == isReel ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}