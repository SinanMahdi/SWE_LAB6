import 'package:flutter/material.dart';

/// Loads a list once, then shows a spinner, an error with Retry, an empty
/// message or the items. Shared by the doctor and hospital result screens.
class AsyncListView<T> extends StatefulWidget {
  const AsyncListView({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyMessage,
    required this.countLabel,
  });

  final Future<List<T>> Function() load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final String Function(int count) countLabel;

  @override
  State<AsyncListView<T>> createState() => _AsyncListViewState<T>();
}

class _AsyncListViewState<T> extends State<AsyncListView<T>> {
  late Future<List<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  // Block body on purpose: an arrow would return the Future from setState,
  // which Flutter rejects ("setState() callback argument returned a Future").
  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _retry, child: const Text('Retry')),
                ],
              ),
            ),
          );
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return Center(
            child: Text(widget.emptyMessage,
                style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                widget.countLabel(items.length),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (context, i) => widget.itemBuilder(context, items[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}
