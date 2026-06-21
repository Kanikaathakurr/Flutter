import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';
import '../widgets/common_widgets.dart';
import 'profile_screen.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});
  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final _api = ApiService();
  bool _loading = true;
  String? _error;
  List<User> _users = [];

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
      final users = await _api.getUsers();
      setState(() {
        _users = users;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Couldn\'t load people. Check your connection and try again.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('People')),
      body: _loading
          ? const LoadingView()
          : _error != null
          ? ErrorView(message: _error!, onRetry: _load)
          : _users.isEmpty
          ? const EmptyView(message: 'No people found.')
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                itemCount: _users.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(user.initials)),
                    title: Text(user.name),
                    subtitle: Text('@${user.username} · ${user.bio}'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(user: user),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
