// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import your custom widgets, screens, and providers
import 'presentation/screens/auth_screen.dart';
import 'presentation/screens/group_selection_screen.dart';
import 'presentation/screens/group_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/widgets/live_map.dart';
import 'providers/app_state_provider.dart';
import 'providers/services_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bgrtgxradihhaaoldxqh.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJncnRneHJhZGloaGFhb2xkeHFoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU5Nzc2MjQsImV4cCI6MjA3MTU1MzYyNH0.mK8KUqxMifMHu5n6dRb9EyCbJidlvphZv_n1yrRjphU',
  );

  runApp(const ProviderScope(child: MyApp()));
}

// Helper to access the Supabase client
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Locator',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data?.session != null) {
          return const HomePage();
        } else {
          return const AuthScreen();
        }
      },
    );
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider to get the currently selected group ID
    final selectedGroupId = ref.watch(selectedGroupIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Locator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(supabaseClientProvider).auth.signOut(),
          ),
        ],
      ),
      // Conditionally display the map or a prompt to select a group
      body: selectedGroupId == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Please select a group to view the map.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const GroupSelectionScreen())),
                    child: const Text('Select Group'),
                  )
                ],
              ),
            )
          : LiveMap(activeGroupId: selectedGroupId),
      floatingActionButton: selectedGroupId == null
          ? null // Hide the FAB if no group is selected
          : FloatingActionButton.extended(
              onPressed: () async {
                // <-- Made async
                try {
                  final locationService = ref.read(locationServiceProvider);
                  await locationService.startRealtimeSharing(selectedGroupId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Started sharing location!')),
                    );
                  }
                } catch (e) {
                  // Catch errors (like GPS being off) and show them
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(e.toString().replaceFirst("Exception: ", "")),
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  }
                }
              },
              label: const Text('Share Location'),
              icon: const Icon(Icons.location_on),
            ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TextButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const GroupsScreen()));
              },
              child: const Text("Create/Join Group"),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const GroupSelectionScreen()));
              },
              child: const Text("Switch Group"),
            ),
          ],
        ),
      ),
    );
  }
}
