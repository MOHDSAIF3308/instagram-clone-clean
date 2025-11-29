import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class UploadStoryScreen extends StatefulWidget {
  @override
  _UploadStoryScreenState createState() => _UploadStoryScreenState();
}

class _UploadStoryScreenState extends State<UploadStoryScreen> {
  File? _file;
  bool _uploading = false;

  void _pick() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (f != null) setState(() => _file = File(f.path));
  }

  void _post() async {
    if (_file == null) return;
    setState(() => _uploading = true);

    bool success = await ApiService.uploadStory(_file!);

    setState(() => _uploading = false);
    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to upload story")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text("Add to Story"), backgroundColor: Colors.transparent),
      body: Center(
        child: _file == null
            ? ElevatedButton(onPressed: _pick, child: Text("Select Image"))
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.file(_file!, height: 500, fit: BoxFit.cover),
            SizedBox(height: 30),
            _uploading
                ? CircularProgressIndicator()
                : ElevatedButton(onPressed: _post, child: Text("Post Story"))
          ],
        ),
      ),
    );
  }
}
