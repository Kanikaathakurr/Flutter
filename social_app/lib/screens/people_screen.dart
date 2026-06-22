import 'package:flutter/material.dart';
//import '../api_service.dart';
//import '../models.dart';
import '../widgets/common_widgets.dart';
import 'profile_screen.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});
  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('People')),
      body: provider.loading
          ? const LoadingView()
          : provider.error != null
          ? ErrorView(message: provider.error!, onRetry: provider.loadUsers)
          : provider.users.isEmpty
          ? const EmptyView(message: 'No people found.')
          : RefreshIndicator(
              onRefresh: provider.loadUsers,
              child: ListView.separated(
                itemCount: provider.users.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (context, index) {
                  final user = provider.users[index];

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
