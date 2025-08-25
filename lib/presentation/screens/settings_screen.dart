// lib/presentation/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/sharing_provider.dart';
import '../widgets/sharing_controls.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userGroups = ref.watch(userGroupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sharing Settings')),
      body: ListView(
        children: [
          const GlobalSharingToggle(),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Per-Group Settings',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          userGroups.when(
            data: (groups) {
              if (groups.isEmpty) {
                return const ListTile(
                    title: Text('You have not joined any groups.'));
              }
              return Column(
                children: groups
                    .map((group) => GroupSharingToggle(
                          groupId: group.id,
                          groupName: group.name,
                        ))
                    .toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) =>
                Center(child: Text('Error loading groups: $err')),
          ),
        ],
      ),
    );
  }
}
