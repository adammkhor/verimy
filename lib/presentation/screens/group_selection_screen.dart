// lib/presentation/screens/group_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/sharing_provider.dart';

class GroupSelectionScreen extends ConsumerWidget {
  const GroupSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userGroups = ref.watch(userGroupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select a Group')),
      body: userGroups.when(
        data: (groups) {
          if (groups.isEmpty) {
            return const Center(child: Text('You have not joined any groups.'));
          }
          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              return ListTile(
                title: Text(group.name),
                onTap: () {
                  ref.read(selectedGroupIdProvider.notifier).set(group.id);
                  Navigator.pop(context);
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
