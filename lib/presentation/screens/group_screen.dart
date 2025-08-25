// lib/presentation/screens/groups_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/services_provider.dart'; // Import your providers

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupNameController = TextEditingController();
    final passwordController = TextEditingController();

    void showMessage(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Create or Join a Group')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: groupNameController,
              decoration: const InputDecoration(labelText: 'Group Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                try {
                  // Use ref.read to access the service and call the method
                  final groupService = ref.read(groupServiceProvider);
                  await groupService.createGroup(
                    groupNameController.text.trim(),
                    passwordController.text.trim(),
                  );
                  showMessage('Group created successfully!');
                  Navigator.pop(context); // Go back after success
                } catch (e) {
                  showMessage('Error creating group: ${e.toString()}');
                }
              },
              child: const Text('Create Group'),
            ),
            const SizedBox(height: 12),
            // You would add the "Join Group" logic here similarly
          ],
        ),
      ),
    );
  }
}
