import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/contacts_provider.dart';
import '../widgets/contact_tile.dart';
import '../widgets/favorites_strip.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(contactsControllerProvider.notifier).loadInitial(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final contactsState = ref.watch(contactsControllerProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat App'),
        actions: [
          IconButton(
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search),
            tooltip: 'Search users',
          ),
          IconButton(
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(contactsControllerProvider.notifier).refresh(),
        child: ListView(
          children: [
            if (user != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Welcome, ${user.name}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            if (contactsState.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  contactsState.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FavoritesStrip(
              favorites: contactsState.favorites,
              onTap: (contact) {
                context.push(
                  '/chat/${contact.id}',
                  extra: {'name': contact.name},
                );
              },
            ),
            if (contactsState.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (contactsState.contacts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No contacts yet.')),
              )
            else
              ...contactsState.contacts.map(
                (contact) => Column(
                  children: [
                    ContactTile(
                      contact: contact,
                      onTap: () {
                        context.push(
                          '/chat/${contact.id}',
                          extra: {'name': contact.name},
                        );
                      },
                    ),
                    const Divider(height: 1),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
