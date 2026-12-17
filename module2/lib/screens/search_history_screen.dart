import 'package:flutter/material.dart';

import '../services/search_history_service.dart';

class SearchHistoryScreen extends StatefulWidget {
  const SearchHistoryScreen({required this.service, super.key});

  final SearchHistoryService service;

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  final TextEditingController _queryController = TextEditingController();
  List<String> _history = <String>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final history = await widget.service.getAll();
    if (!mounted) return;
    setState(() {
      _history = history;
      _loading = false;
    });
  }

  Future<void> _addQuery() async {
    await widget.service.add(_queryController.text);
    _queryController.clear();
    await _loadHistory();
  }

  Future<void> _removeQuery(String query) async {
    await widget.service.remove(query);
    await _loadHistory();
  }

  Future<void> _clearHistory() async {
    await widget.service.clear();
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія пошуку'),
        actions: [
          IconButton(
            tooltip: 'Очистити історію',
            onPressed: _history.isEmpty ? null : _clearHistory,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('search-input'),
                  controller: _queryController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _addQuery(),
                  decoration: const InputDecoration(
                    labelText: 'Пошуковий запит',
                    hintText: 'Наприклад, Flutter storage',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const Key('add-query-button'),
                  onPressed: _addQuery,
                  icon: const Icon(Icons.add),
                  label: const Text('Додати до історії'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _history.isEmpty
                ? const _HistoryMessage(
                    icon: Icons.manage_search,
                    message: 'Історія поки порожня. Додайте перший запит.',
                  )
                : ListView.separated(
                    key: const Key('search-history-list'),
                    itemCount: _history.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final query = _history[index];
                      return ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(query),
                        trailing: IconButton(
                          tooltip: 'Видалити запит',
                          onPressed: () => _removeQuery(query),
                          icon: const Icon(Icons.close),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
