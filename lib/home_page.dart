import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_repository.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().user;
    final name = user?.displayName;
    final identity = name != null && name.isNotEmpty ? name : user?.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome!', style: TextStyle(fontSize: 24)),
            if (identity != null && identity.isNotEmpty) Text(identity),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                try {
                  await context.read<AuthRepository>().signOut();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Unable to sign out. Please try again.'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
