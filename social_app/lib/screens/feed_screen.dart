import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';
import '../widgets/common_widgets.dart';
import '../widgets/post_card.dart';
import 'post_detail_screen.dart';
import 'post_form_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _api = ApiService();

  bool _loading = true;
  String? _error;
  List<Post> _posts = [];
  Map<int, String> _authorNames = {}; // userId -> name, for showing who posted

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([_api.getPosts(), _api.getUsers()]);
      final posts = results[0] as List<Post>;
      final users = results[1] as List<User>;
      setState(() {
        _posts = posts;
        _authorNames = {for (final u in users) u.id: u.name};
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error =
            'Couldn\'t load the feed. Check your connection and try again.';
        _loading = false;
      });
    }
  }

  Future<void> _openComposer() async {
    final created = await Navigator.of(
      context,
    ).push<Post>(MaterialPageRoute(builder: (_) => const PostFormScreen()));
    if (created != null) {
      setState(() => _posts = [created, ..._posts]);
    }
  }

  Future<void> _openEdit(Post post) async {
    final updated = await Navigator.of(context).push<Post>(
      MaterialPageRoute(builder: (_) => PostFormScreen(existingPost: post)),
    );
    if (updated != null) {
      setState(() {
        final i = _posts.indexWhere((p) => p.id == post.id);
        if (i != -1) _posts[i] = updated;
      });
    }
  }

  Future<void> _delete(Post post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('This can\'t be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _api.deletePost(post.id);
      setState(() => _posts.removeWhere((p) => p.id == post.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not delete post.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pulse')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openComposer,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
          ? ErrorView(message: _error!, onRetry: _load)
          : _posts.isEmpty
          ? const EmptyView(
              message: 'No posts yet. Tap + to share the first one.',
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                itemCount: _posts.length,
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  return PostCard(
                    post: post,
                    authorName: _authorNames[post.userId] ?? 'Unknown',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(post: post),
                      ),
                    ),
                    onLike: () => setState(() => post.isLiked = !post.isLiked),
                    onEdit: () => _openEdit(post),
                    onDelete: () => _delete(post),
                  );
                },
              ),
            ),
    );
  }
}
