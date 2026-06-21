import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';
import 'post_detail_screen.dart';
import '../widgets/common_widgets.dart';
import '../widgets/post_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});
  final User user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _api = ApiService();
  bool _loading = true;
  String? _error;
  List<Post> _posts = [];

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
      final posts = await _api.getPostsByUser(widget.user.id);
      setState(() {
        _posts = posts;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error =
            'Couldn\'t load this profile\'s posts. Check your connection and try again.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  child: Text(
                    widget.user.initials,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.user.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('@${widget.user.username}'),
                const SizedBox(height: 8),
                Text(
                  '"${widget.user.bio}"',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Posts',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_loading)
            const Padding(padding: EdgeInsets.all(24), child: LoadingView())
          else if (_error != null)
            ErrorView(message: _error!, onRetry: _load)
          else if (_posts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: EmptyView(message: 'No posts yet.'),
            )
          else
            ..._posts.map(
              (post) => PostCard(
                post: post,
                authorName: widget.user.name,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PostDetailScreen(post: post),
                  ),
                ),
                // Read-only profile feed: no like/edit/delete affordances here.
                onLike: () {},
              ),
            ),
        ],
      ),
    );
  }
}
