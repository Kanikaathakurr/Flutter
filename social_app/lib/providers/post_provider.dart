import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';

class PostProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool loading = false;
  String? error;

  List<Post> posts = [];

  Future<void> loadPosts() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      posts = await _api.getPosts();

      loading = false;
      notifyListeners();
    } catch (e) {
      error = 'Could not load posts';
      loading = false;
      notifyListeners();
    }
  }

  void toggleLike(Post post) {
    post.isLiked = !post.isLiked;
    notifyListeners();
  }

  void addPost(Post post) {
    posts.insert(0, post);
    notifyListeners();
  }

  void updatePost(Post updatedPost) {
    final index = posts.indexWhere((p) => p.id == updatedPost.id);

    if (index != -1) {
      posts[index] = updatedPost;
      notifyListeners();
    }
  }

  void removePost(int id) {
    posts.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
