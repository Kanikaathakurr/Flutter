import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';

class UserProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool loading = false;
  String? error;

  List<User> users = [];

  Future<void> loadUsers() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      users = await _api.getUsers();

      loading = false;
      notifyListeners();
    } catch (e) {
      error = 'Could not load users';
      loading = false;
      notifyListeners();
    }
  }

  String getUserName(int userId) {
    try {
      return users.firstWhere((u) => u.id == userId).name;
    } catch (_) {
      return 'Unknown';
    }
  }
}
