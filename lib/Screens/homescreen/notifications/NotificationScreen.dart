import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/notification_provider.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import '../../profile/MyOrdersScreen.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationProvider.notifier).reload();
    });
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'order':
        return Icons.local_shipping_outlined;
      case 'booking':
        return Icons.calendar_month;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomBackButton(),
                  const Text(
                    'Notification',
                    style: TextStyle(
                      fontFamily: 'Microgramma',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00392F),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // Sub header: Recent [count] & Mark all as Read
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Recent',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 14,
                          color: Color(0xFF00392F),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFF00392F),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            fontFamily: 'Microgramma',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (notifications.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        ref.read(notificationProvider.notifier).markAllAsRead();
                      },
                      child: const Text(
                        'Mark all as Read',
                        style: TextStyle(
                          fontFamily: 'Microgramma',
                          fontSize: 12,
                          color: Color(0xFF00392F),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Notification List or Empty State
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE6F3F0),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                size: 40,
                                color: Color(0xFF00392F),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Notifications Yet',
                              style: TextStyle(
                                fontFamily: 'Microgramma',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00392F),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Order confirmations, delivery updates, and booking alerts will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12.5,
                                color: Colors.grey.shade600,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: notifications.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            color: Colors.grey.shade200,
                          ),
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return InkWell(
                              onTap: () {
                                ref
                                    .read(notificationProvider.notifier)
                                    .markAsRead(notification.id);
                                if (notification.type == 'order') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const MyOrdersScreen(),
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                color: notification.isRead
                                    ? Colors.white
                                    : const Color(0xFFF2FAF8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE6F3F0),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        _iconForType(notification.type),
                                        color: const Color(0xFF00392F),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            notification.title,
                                            style: const TextStyle(
                                              fontFamily: 'Microgramma',
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF00392F),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            notification.description,
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 12,
                                              color: Colors.grey.shade700,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      notification.time,
                                      style: const TextStyle(
                                        fontFamily: 'Microgramma',
                                        fontSize: 11,
                                        color: Color(0xFF00392F),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
