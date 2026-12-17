import 'package:flutter/material.dart';

import '../models/user.dart';
import '../repositories/users_repository.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({required this.repository, super.key});

  final UsersRepository repository;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late Future<UsersLoadResult> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = widget.repository.loadUsers();
  }

  void _retry() {
    setState(() => _usersFuture = widget.repository.loadUsers());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Користувачі з API'),
        actions: [
          IconButton(
            tooltip: 'Оновити дані',
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<UsersLoadResult>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _UsersError(
              message: snapshot.error.toString(),
              onRetry: _retry,
            );
          }

          final result = snapshot.data!;
          if (result.users.isEmpty) {
            return const Center(child: Text('Список користувачів порожній.'));
          }

          return Column(
            children: [
              if (result.fromCache)
                MaterialBanner(
                  leading: const Icon(Icons.cloud_off_outlined),
                  content: const Text(
                    'Немає з’єднання. Показано останні збережені дані.',
                  ),
                  actions: [
                    TextButton(onPressed: _retry, child: const Text('Оновити')),
                  ],
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: result.users.length,
                  itemBuilder: (context, index) =>
                      _UserCard(user: result.users[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(user.id.toString())),
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            const SizedBox(height: 4),
            Text(
              [
                user.address.city,
                user.address.street,
                user.address.suite,
              ].where((part) => part.isNotEmpty).join(', '),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _UsersError extends StatelessWidget {
  const _UsersError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторити'),
            ),
          ],
        ),
      ),
    );
  }
}
