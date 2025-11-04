import 'package:flutter/material.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final IconData icon;
  final Color iconColor;
  final bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.iconColor,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Новый Reels набрал 10K просмотров!',
      message: 'Ваш Reels "Риелс про путешествия" преодолел отметку в 10K просмотров',
      time: DateTime.now().subtract(const Duration(minutes: 5)),
      icon: Icons.trending_up,
      iconColor: Colors.green,
    ),
    NotificationItem(
      id: '2',
      title: 'Новый анализ готов',
      message: 'Детальный анализ вашего Reels завершен. Проверьте рекомендации',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      icon: Icons.analytics,
      iconColor: Colors.blue,
    ),
    NotificationItem(
      id: '3',
      title: 'Топовое место в категории',
      message: 'Ваш контент вошел в топ-10 вирусных Reels этой недели',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      icon: Icons.star,
      iconColor: Colors.orange,
    ),
    NotificationItem(
      id: '4',
      title: 'Обновление системы',
      message: 'Новые функции аналитики теперь доступны в вашем аккаунте',
      time: DateTime.now().subtract(const Duration(days: 1)),
      icon: Icons.update,
      iconColor: Colors.purple,
      isRead: true,
    ),
    NotificationItem(
      id: '5',
      title: 'Рекомендация по улучшению',
      message: 'Ваш Reels может улучшиться, если добавить эмоциональные триггеры',
      time: DateTime.now().subtract(const Duration(days: 2)),
      icon: Icons.lightbulb,
      iconColor: Colors.amber,
      isRead: true,
    ),
  ];

  void _markAsRead(String id) {
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = NotificationItem(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          time: _notifications[index].time,
          icon: _notifications[index].icon,
          iconColor: _notifications[index].iconColor,
          isRead: true,
        );
      }
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = NotificationItem(
          id: _notifications[i].id,
          title: _notifications[i].title,
          message: _notifications[i].message,
          time: _notifications[i].time,
          icon: _notifications[i].icon,
          iconColor: _notifications[i].iconColor,
          isRead: true,
        );
      }
    });
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} мин назад';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ч назад';
    } else {
      return '${difference.inDays} дн назад';
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Уведомления'),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Отметить все',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Нет уведомлений',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return Dismissible(
                  key: Key(notification.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    setState(() {
                      _notifications.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Уведомление удалено')),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    color: notification.isRead ? Colors.white : Colors.blue[50],
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: notification.iconColor.withOpacity(0.1),
                        child: Icon(
                          notification.icon,
                          color: notification.iconColor,
                        ),
                      ),
                      title: Text(
                        notification.title,
                        style: TextStyle(
                          fontWeight: notification.isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(notification.message),
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(notification.time),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      trailing: notification.isRead
                          ? null
                          : Icon(Icons.circle, color: Colors.blue, size: 8),
                      onTap: () {
                        _markAsRead(notification.id);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

