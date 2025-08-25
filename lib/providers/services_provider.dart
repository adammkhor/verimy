// lib/providers/services_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/group_service.dart';
import '../services/location_service.dart';
import '../services/sharing_service.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
final groupServiceProvider = Provider<GroupService>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return GroupService(supabaseClient);
});
final locationServiceProvider = Provider<LocationService>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return LocationService(supabaseClient);
});
final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});
final sharingServiceProvider = Provider<SharingService>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  final prefs = ref.watch(sharedPreferencesProvider).asData?.value;
  if (prefs == null) {
    throw Exception("SharedPreferences not initialized");
  }
  return SharingService(supabaseClient, prefs);
});
