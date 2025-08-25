// lib/providers/sharing_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/group_model.dart';
import 'services_provider.dart';

final globalSharingStatusProvider = FutureProvider<bool>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return prefs.getBool('global_sharing_enabled') ?? true;
});

final groupSharingStatusProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, groupId) {
  final sharingService = ref.watch(sharingServiceProvider);
  return sharingService.isSharingEnabled(groupId);
});

final userGroupsProvider = FutureProvider<List<Group>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId = supabase.auth.currentUser!.id;

  final memberResponse = await supabase
      .from('group_members')
      .select('group_id')
      .eq('user_id', userId);

  if (memberResponse.isEmpty) {
    return [];
  }

  final groupIds =
      memberResponse.map((row) => row['group_id'] as String).toList();

  // This is the corrected line for your package version
  final groupsResponse = await supabase
      .from('groups')
      .select()
      .inFilter('id', groupIds); // <-- Use inFilter instead of in

  return groupsResponse.map((json) => Group.fromJson(json)).toList();
});
