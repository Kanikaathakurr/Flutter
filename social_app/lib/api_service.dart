import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// The only class in the app that talks to the network. Every screen calls
/// straight into here — no repository, no service-per-resource split. For
/// an app this size, one class with one method per endpoint is easier to
/// read top-to-bottom than five small classes wired together.
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Post>> getPosts() async {
    final res = await http.get(Uri.parse('$_baseUrl/posts'));
    _checkStatus(res);
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Post.fromJson(e)).toList();
  }

  Future<List<Comment>> getComments(int postId) async {
    final res = await http.get(Uri.parse('$_baseUrl/posts/$postId/comments'));
    _checkStatus(res);
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Comment.fromJson(e)).toList();
  }

  Future<Post> createPost({
    required int userId,
    required String title,
    required String body,
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/posts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'title': title, 'body': body}),
    );
    _checkStatus(res);
    return Post.fromJson(jsonDecode(res.body));
  }

  /// PUT — full update.
  Future<void> updatePost(Post post) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/posts/${post.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(post.toJson()),
    );
    _checkStatus(res);
  }

  /// PATCH — partial update. We don't bother parsing the response since
  /// the caller already knows the new body and updates its own UI state.
  Future<void> patchPostBody(int id, String newBody) async {
    final res = await http.patch(
      Uri.parse('$_baseUrl/posts/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'body': newBody}),
    );
    _checkStatus(res);
  }

  Future<void> deletePost(int id) async {
    final res = await http.delete(Uri.parse('$_baseUrl/posts/$id'));
    _checkStatus(res);
  }

  Future<List<User>> getUsers() async {
    final res = await http.get(Uri.parse('$_baseUrl/users'));
    _checkStatus(res);
    final list = jsonDecode(res.body) as List;
    return list.map((e) => User.fromJson(e)).toList();
  }

  Future<List<Post>> getPostsByUser(int userId) async {
    final res = await http.get(Uri.parse('$_baseUrl/posts?userId=$userId'));
    _checkStatus(res);
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Post.fromJson(e)).toList();
  }

  void _checkStatus(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Request failed (${res.statusCode}). Please try again.');
    }
  }
}
