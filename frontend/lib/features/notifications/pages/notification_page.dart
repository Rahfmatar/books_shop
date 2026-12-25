import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/widgets/language_toggle_button.dart';
import 'package:frontend/features/notifications/models/mock_notifications.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final hasUnread = notifications.any((n) => !n.isRead);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('notifications.title')),
        // actions: const [LanguageToggleButton()],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // أيقونة الجرس داخل دائرة دافئة
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        size: 64,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      context.tr('notifications.empty_title'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('notifications.empty_subtitle'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () {
                        // لاحقاً هون بنستدعي دالة جلب الإشعارات من الـ API
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(context.tr('notifications.refresh')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: BorderSide(color: primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // زر "تحديد الكل كمقروء" يظهر فقط إذا في إشعارات غير مقروءة
                if (hasUnread)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            for (var i = 0; i < notifications.length; i++) {
                              notifications[i] = notifications[i].copyWith(
                                isRead: true,
                              );
                            }
                          });
                        },
                        icon: const Icon(Icons.done_all, size: 18),
                        label: Text(
                          context.tr('notifications.read_all'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: primaryColor,
                        ),
                      ),
                    ),
                  ),

                // قائمة الإشعارات داخل Expanded
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      final isUnread = !item.isRead;
                      final iconColor = _getNotificationColor(
                        item.type,
                        primaryColor,
                      );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: isUnread ? 2 : 0.8,
                        color: isUnread
                            ? const Color(0xfffff8f5)
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: isUnread
                              ? BorderSide(color: primaryColor, width: 1.5)
                              : BorderSide(
                                  color: primaryColor.withOpacity(0.3),
                                  width: 1,
                                ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          onTap: () {
                            if (isUnread) {
                              setState(() {
                                notifications[index] = item.copyWith(
                                  isRead: true,
                                );
                              });
                            }
                          },
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: iconColor.withOpacity(0.15),
                            child: Icon(
                              _getNotificationIcon(item.type),
                              color: iconColor,
                              size: 22,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: TextStyle(
                                    fontWeight: isUnread
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                              if (isUnread)
                                Container(
                                  width: 9,
                                  height: 9,
                                  margin: const EdgeInsetsDirectional.only(
                                    start: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.body,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[700],
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.createdAt,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'order_ready':
        return Icons.menu_book_rounded;
      case 'return_reminder':
        return Icons.calendar_today_rounded;
      case 'order_preparing':
        return Icons.inventory_2_outlined;
      case 'order_confirmed':
        return Icons.check_circle_outline;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getNotificationColor(String type, Color primaryColor) {
    switch (type) {
      case 'order_ready':
        return primaryColor;
      case 'return_reminder':
        return Colors.orange[700]!;
      case 'order_preparing':
        return Colors.blue[700]!;
      case 'order_confirmed':
        return Colors.green[700]!;
      default:
        return Colors.grey[700]!;
    }
  }
}
