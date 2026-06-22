import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';
import '../widgets/common_widgets.dart';
import '../widgets/post_card.dart';
import 'post_detail_screen.dart';
import 'post_form_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().loadPosts();
      context.read<UserProvider>().loadUsers();
    });
  }

  Future<void> _openComposer() async {
    final created = await Navigator.of(
      context,
    ).push<Post>(MaterialPageRoute(builder: (_) => const PostFormScreen()));

    if (created != null && mounted) {
      context.read<PostProvider>().addPost(created);
    }
  }

  Future<void> _openEdit(Post post) async {
    final updated = await Navigator.of(context).push<Post>(
      MaterialPageRoute(builder: (_) => PostFormScreen(existingPost: post)),
    );

    if (updated != null && mounted) {
      context.read<PostProvider>().updatePost(updated);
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
      await ApiService().deletePost(post.id);

      if (mounted) {
        context.read<PostProvider>().removePost(post.id);
      }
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
    final postProvider = context.watch<PostProvider>();
    final userProvider = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Social App',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openComposer,
        child: const Icon(Icons.add),
      ),
      body: postProvider.loading
          ? const LoadingView()
          : postProvider.error != null
          ? ErrorView(
              message: postProvider.error!,
              onRetry: postProvider.loadPosts,
            )
          : postProvider.posts.isEmpty
          ? const EmptyView(
              message: 'No posts yet. Tap + to share the first one.',
            )
          : RefreshIndicator(
              onRefresh: postProvider.loadPosts,
              child: ListView.builder(
                itemCount: postProvider.posts.length,
                itemBuilder: (context, index) {
                  final post = postProvider.posts[index];

                  return PostCard(
                    post: post,
                    authorName: userProvider.getUserName(post.userId),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(post: post),
                      ),
                    ),
                    onLike: () => postProvider.toggleLike(post),
                    onEdit: () => _openEdit(post),
                    onDelete: () => _delete(post),
                  );
                },
              ),
            ),
    );
  }
}
