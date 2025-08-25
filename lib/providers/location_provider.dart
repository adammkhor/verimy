// lib/providers/location_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/location_update_model.dart'; // Import your model

final locationUpdatesProvider = StreamProvider.autoDispose
    .family<List<LocationUpdate>, String>((ref, groupId) {
  final supabase = Supabase.instance.client;

  // Listen to the 'location_updates' table for changes
  final stream = supabase
      .from('location_updates')
      .stream(primaryKey: ['id'])
      .eq('group_id', groupId) // Only get updates for the specified group
      .order('timestamp', ascending: false);

  // Convert the raw data into a list of LocationUpdate objects
  return stream.map((data) {
    return data.map((item) => LocationUpdate.fromJson(item)).toList();
  });
});
