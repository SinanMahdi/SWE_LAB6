import 'package:flutter/material.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/app_notification.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification>? _items;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_items == null) _load();
  }

  Future<void> _load() async {
    try {
      final items = await AppScope.of(context).notifications.mine();
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _open(int index) async {
    final n = _items![index];
    if (n.read) return;
    await AppScope.of(context).notifications.markRead(n.id);
    if (mounted) setState(() => _items![index] = n.markedRead());
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: _error != null
          ? Center(child: Text(_error!))
          : items == null
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(child: Text('No notifications yet.'))
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final n = items[i];
                        return ListTile(
                          leading: Icon(
                            n.read ? Icons.notifications_none : Icons.notifications_active,
                            color: n.read ? Colors.grey : Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(n.title,
                              style: TextStyle(
                                  fontWeight: n.read ? FontWeight.normal : FontWeight.bold)),
                          subtitle: Text(n.body),
                          onTap: () => _open(i),
                        );
                      },
                    ),
    );
  }
}
