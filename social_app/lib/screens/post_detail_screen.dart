import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';
import '../widgets/common_widgets.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.post});
  final Post post;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _api = ApiService();
  bool _loading = true;
  String? _error;
  List<Comment> _comments = [];
  late String _bodyText; // local mirror of widget.post.body, so a quick edit
  // can update what's shown without needing the model itself to be mutable.

  @override
  void initState() {
    super.initState();
    _bodyText = widget.post.body;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final comments = await _api.getComments(widget.post.id);
      setState(() {
        _comments = comments;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error =
            'Couldn\'t load comments. Check your connection and try again.';
        _loading = false;
      });
    }
  }

  /// PATCH demo — a lightweight "quick edit" that only updates the body,
  /// separate from the full PUT-based edit screen reachable from the feed.
  Future<void> _quickEditBody() async {
    final controller = TextEditingController(text: widget.post.body);
    final newBody = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Quick edit caption'),
        content: TextField(controller: controller, maxLines: 4),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newBody == null || newBody.isEmpty) return;
    try {
      await _api.patchPostBody(widget.post.id, newBody);
      setState(() => _bodyText = newBody);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Caption updated.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update caption.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwn = widget.post.userId == kCurrentUserId;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          if (isOwn)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: _quickEditBody,
              tooltip: 'Quick edit caption',
            ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.post.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(_bodyText, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Comments (${_comments.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_loading)
            const Padding(padding: EdgeInsets.all(24), child: LoadingView())
          else if (_error != null)
            ErrorView(message: _error!, onRetry: _load)
          else if (_comments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: EmptyView(message: 'No comments yet.'),
            )
          else
            ..._comments.map(
              (c) => ListTile(
                leading: CircleAvatar(
                  child: Text(
                    c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                  ),
                ),
                title: Text(c.name),
                subtitle: Text('${c.email}\n${c.body}'),
                isThreeLine: true,
              ),
            ),
        ],
      ),
    );
  }
}
