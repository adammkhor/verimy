// lib/services/group_service.dart
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/group_model.dart'; // Import the Group model
import '../utils/constants.dart'; // Import your constants

class GroupService {
  final SupabaseClient _supabase;

  GroupService(this._supabase);

  Future<Group> createGroup(String name, String password) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final passwordHash = _hashPassword(password);

    final response = await _supabase
        .from('groups')
        .insert({
          'name': name,
          'password_hash': passwordHash,
          'created_by': userId,
        })
        .select()
        .single();

    // Auto-join the creator to the group
    await _supabase.from('group_members').insert({
      'group_id': response['id'],
      'user_id': userId,
    });

    return Group.fromJson(response);
  }

  Future<Group> joinGroup(String groupId, String password) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Fetch the group to verify the password
    final group =
        await _supabase.from('groups').select().eq('id', groupId).single();

    if (!_verifyPassword(password, group['password_hash'])) {
      throw Exception('Incorrect password');
    }

    // Add user to the group
    await _supabase.from('group_members').upsert({
      'group_id': groupId,
      'user_id': userId,
    },
        onConflict:
            'group_id, user_id'); // Use upsert to prevent errors if already a member

    return Group.fromJson(group);
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password + AppConstants.salt); // Use the salt
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  bool _verifyPassword(String password, String storedHash) {
    return _hashPassword(password) == storedHash;
  }
}
