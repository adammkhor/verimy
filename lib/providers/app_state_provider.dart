// lib/providers/app_state_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _selectedGroupIdKey = 'selectedGroupId';

final selectedGroupIdProvider =
    NotifierProvider<SelectedGroupIdNotifier, String?>(
  SelectedGroupIdNotifier.new,
);

class SelectedGroupIdNotifier extends Notifier<String?> {
  @override
  String? build() {
    _loadInitialState();
    return null;
  }

  Future<void> _loadInitialState() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(_selectedGroupIdKey);
  }

  Future<void> set(String? groupId) async {
    final prefs = await SharedPreferences.getInstance();
    if (groupId == null) {
      await prefs.remove(_selectedGroupIdKey);
    } else {
      await prefs.setString(_selectedGroupIdKey, groupId);
    }
    state = groupId;
  }
}
