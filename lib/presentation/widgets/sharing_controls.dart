// lib/presentation/widgets/sharing_controls.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/services_provider.dart';
import '../../providers/sharing_provider.dart';

// The master switch for all location sharing
class GlobalSharingToggle extends ConsumerWidget {
  const GlobalSharingToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final globalStatus = ref.watch(globalSharingStatusProvider);

    return globalStatus.when(
      data: (isSharing) => SwitchListTile(
        title: const Text('Enable Location Sharing'),
        subtitle: const Text('Master control for all groups'),
        value: isSharing,
        onChanged: (value) async {
          await ref.read(sharingServiceProvider).setGlobalSharing(value);
          ref.invalidate(globalSharingStatusProvider); // Refresh the state
          ref.invalidate(userGroupsProvider); // Refresh group statuses too
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}

// A switch for an individual group
class GroupSharingToggle extends ConsumerWidget {
  final String groupId;
  final String groupName;

  const GroupSharingToggle(
      {required this.groupId, required this.groupName, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupStatus = ref.watch(groupSharingStatusProvider(groupId));

    return groupStatus.when(
      data: (isSharing) => SwitchListTile(
        title: Text(groupName),
        value: isSharing,
        onChanged: (value) async {
          await ref
              .read(sharingServiceProvider)
              .setGroupSharing(groupId, value);
          ref.invalidate(groupSharingStatusProvider(
              groupId)); // Refresh this specific switch
        },
      ),
      loading: () => ListTile(
          title: Text(groupName), trailing: const CircularProgressIndicator()),
      error: (err, stack) =>
          ListTile(title: Text('Error loading status for $groupName')),
    );
  }
}
