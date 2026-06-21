import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';

class PostFormScreen extends StatefulWidget {
  const PostFormScreen({super.key, this.existingPost});
  final Post? existingPost;

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.existingPost?.title ?? '',
  );
  late final _bodyController = TextEditingController(
    text: widget.existingPost?.body ?? '',
  );
  bool _submitting = false;

  bool get _isEdit => widget.existingPost != null;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    try {
      Post result;
      if (_isEdit) {
        final updated = Post(
          id: widget.existingPost!.id,
          userId: kCurrentUserId,
          title: title,
          body: body,
        );
        await _api.updatePost(updated); // PUT
        result = updated;
      } else {
        result = await _api.createPost(
          userId: kCurrentUserId,
          title: title,
          body: body,
        ); // POST
      }
      if (mounted) Navigator.of(context).pop(result);
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your post. ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit post' : 'New post')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Give your post a title.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyController,
              decoration: const InputDecoration(
                labelText: 'What\'s on your mind?',
                border: OutlineInputBorder(),
              ),
              minLines: 5,
              maxLines: 10,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Write something to share.'
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_isEdit ? 'Save changes' : 'Post'),
            ),
          ],
        ),
      ),
    );
  }
}
