// lib/services/sharing_service.dart

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SharingService {
  final SupabaseClient _supabase;
  final SharedPreferences _prefs;

  SharingService(this._supabase, this._prefs);

  /// Sets the global "master switch" for location sharing.
  Future<void> setGlobalSharing(bool enabled) async {
    await _prefs.setBool('global_sharing_enabled', enabled);
  }

  /// Sets the sharing preference for a single group.
  Future<void> setGroupSharing(String groupId, bool enabled) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _supabase
        .from('group_members')
        .update({'sharing_enabled': enabled}).match(
            {'group_id': groupId, 'user_id': userId});
  }

  /// Checks if sharing is enabled for a specific group.
  /// It first checks the global setting, then the group-specific setting.
  Future<bool> isSharingEnabled(String groupId) async {
    // 1. Check the global master switch first.
    // If it's not set, default to true.
    final globalEnabled = _prefs.getBool('global_sharing_enabled') ?? true;
    if (!globalEnabled) {
      return false; // If the master switch is off, sharing is always off.
    }

    // 2. If the master switch is on, check the group-specific setting.
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('group_members')
        .select('sharing_enabled')
        .match({
      'group_id': groupId,
      'user_id': userId
    }).single(); // Use .single() to get exactly one row.

    // The 'sharing_enabled' column could be null, so default to true if it is.
    return response['sharing_enabled'] ?? true;
  }
}
