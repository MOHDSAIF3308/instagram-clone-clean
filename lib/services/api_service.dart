import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
static const String _computerIp = "192.168.0.104"; // Change to your local IP
static const Duration _timeout = Duration(seconds: 20);

static String get baseUrl {
if (kIsWeb) {
return "http://127.0.0.1:5000/api";
}
return "http://$_computerIp:5000/api";
}

static Future<Map<String, String>> getHeaders() async {
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('token');
return {
"Content-Type": "application/json",
if (token != null) "Authorization": "Bearer $token",
};
}

static Future<String?> getUserId() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getString('userId');
}

// ── AUTH ───────────────────────────────────────────────────────────────────
static Future<Map<String, dynamic>> login(String identifier, String password) async {
try {
final res = await http
    .post(
Uri.parse('$baseUrl/auth/login'),
headers: {'Content-Type': 'application/json'},
body: jsonEncode({'identifier': identifier, 'password': password}),
)
    .timeout(_timeout);

final body = jsonDecode(res.body);
if (res.statusCode == 200) return body;
return {'error': body['error'] ?? 'Login failed'};
} catch (e) {
return {'error': 'Connection error: $e'};
}
}

static Future<Map<String, dynamic>> register(
String username,
String email,
String password,
File? pfp,
) async {
try {
final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/auth/register'));
request.fields['username'] = username;
request.fields['email'] = email;
request.fields['password'] = password;

if (pfp != null) {
request.files.add(
await http.MultipartFile.fromPath(
'profilePic',
pfp.path,
contentType: MediaType('image', 'jpeg'),
),
);
}

final streamedRes = await request.send().timeout(_timeout);
final responseString = await streamedRes.stream.bytesToString();
final body = jsonDecode(responseString);

if (streamedRes.statusCode == 201) return body;
return {'error': body['error'] ?? 'Registration failed'};
} catch (e) {
return {'error': 'Connection error: $e'};
}
}

// ── FEED & SOCIAL ───────────────────────────────────────────────────────────
static Future<List<dynamic>> getFeed() async {
try {
final res = await http.get(Uri.parse('$baseUrl/posts')).timeout(_timeout);
return jsonDecode(res.body) as List<dynamic>;
} catch (e) {
print('getFeed error: $e');
return [];
}
}

static Future<bool> toggleLike(String postId) async {
try {
final res = await http.put(
Uri.parse('$baseUrl/posts/$postId/like'),
headers: await getHeaders(),
);
return res.statusCode == 200;
} catch (e) {
return false;
}
}

static Future<bool> postComment(String postId, String text) async {
try {
final res = await http.post(
Uri.parse('$baseUrl/posts/$postId/comment'),
headers: await getHeaders(),
body: jsonEncode({'text': text}),
);
return res.statusCode == 200;
} catch (e) {
return false;
}
}

// ── USERS & CHAT ───────────────────────────────────────────────────────────
static Future<List<dynamic>> searchUsers(String query) async {
try {
final res = await http
    .get(Uri.parse('$baseUrl/users/search?username=$query'))
    .timeout(_timeout);
return jsonDecode(res.body) as List<dynamic>;
} catch (e) {
return [];
}
}

static Future<List<dynamic>> getFollowing() async {
try {
final res = await http.get(
Uri.parse('$baseUrl/users/following'),
headers: await getHeaders(),
);
return jsonDecode(res.body) as List<dynamic>;
} catch (e) {
return [];
}
}

static Future<bool> followUser(String targetId) async {
try {
final res = await http.put(
Uri.parse('$baseUrl/users/$targetId/follow'),
headers: await getHeaders(),
);
return res.statusCode == 200;
} catch (e) {
return false;
}
}

static Future<List<dynamic>> getConversations() async {
try {
final res = await http.get(
Uri.parse('$baseUrl/messages/conversations'),
headers: await getHeaders(),
).timeout(_timeout);

if (res.statusCode == 200) {
return jsonDecode(res.body) as List<dynamic>;
}
return [];
} catch (e) {
print('getConversations error: $e');
return [];
}
}

static Future<List<dynamic>> getMessages(String otherUserId) async {
try {
final res = await http.get(
Uri.parse('$baseUrl/messages/$otherUserId'),
headers: await getHeaders(),
);
return jsonDecode(res.body) as List<dynamic>;
} catch (e) {
return [];
}
}

// ── UPLOAD POST ─────────────────────────────────────────────────────────────
static Future<bool> uploadMedia(File file, String caption, {bool isVideo = false}) async {
try {
final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/posts'));
final token = (await SharedPreferences.getInstance()).getString('token');
if (token != null) request.headers['Authorization'] = 'Bearer $token';

request.fields['caption'] = caption;
request.fields['type'] = isVideo ? 'video' : 'image';
request.files.add(await http.MultipartFile.fromPath('file', file.path));

final response = await request.send();
return response.statusCode == 201;
} catch (e) {
print('uploadMedia error: $e');
return false;
}
}

// ── STORIES ───────────────────────────────────────────────────────────────
static Future<List<dynamic>> getStories() async {
try {
final res = await http.get(Uri.parse('$baseUrl/stories'), headers: await getHeaders());
return jsonDecode(res.body) as List<dynamic>;
} catch (e) {
return [];
}
}

static Future<bool> uploadStory(File file, {bool isVideo = false}) async {
try {
final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/stories'));
final token = (await SharedPreferences.getInstance()).getString('token');
if (token != null) request.headers['Authorization'] = 'Bearer $token';

request.fields['type'] = isVideo ? 'video' : 'image';
request.files.add(await http.MultipartFile.fromPath('file', file.path));

final response = await request.send();
return response.statusCode == 201;
} catch (e) {
return false;
}
}

// ── REELS ─────────────────────────────────────────────────────────────────
static Future<List<dynamic>> getReels() async {
try {
final res = await http.get(Uri.parse('$baseUrl/posts?type=video')).timeout(_timeout);
final List<dynamic> posts = jsonDecode(res.body);
return posts.where((post) => post['mediaType'] == 'video').toList();
} catch (e) {
print('getReels error: $e');
return [];
}
}

// ── USER PROFILE ───────────────────────────────────────────────────────────
static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
try {
final res = await http.get(
Uri.parse('$baseUrl/users/$userId'),
headers: await getHeaders(),
).timeout(_timeout);

if (res.statusCode == 200) {
return jsonDecode(res.body) as Map<String, dynamic>;
}
return null;
} catch (e) {
print('getUserProfile error: $e');
return null;
}
}

// ── SUGGESTED USERS ───────────────────────────────────────────────────────
static Future<List<dynamic>> getSuggestedUsers() async {
try {
final res = await http.get(
Uri.parse('$baseUrl/users/suggested'),
headers: await getHeaders(),
).timeout(_timeout);
return jsonDecode(res.body) as List<dynamic>;
} catch (e) {
print('getSuggestedUsers error: $e');
return [];
}
}
}