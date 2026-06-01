import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_storage_service.dart';

class NotificationService extends GetxService {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;

  final SupabaseClient _supabase = Supabase.instance.client;
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  RealtimeChannel? _notificationsChannel;

  Future<NotificationService> init() async {
    await fetchNotifications();
    _listenToNotifications();
    return this;
  }

  void _listenToNotifications() {
    final userId = _storage.userId;
    if (userId == null) return;

    // Simple polling every 5 seconds instead of realtime
    Future.delayed(const Duration(seconds: 5), () {
      fetchNotifications();
      _listenToNotifications(); // Continue polling
    });
  }

  Future<void> fetchNotifications({int page = 1, int limit = 20}) async {
    try {
      final userId = _storage.userId;
      if (userId == null) return;

      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .range((page - 1) * limit, page * limit - 1);

      final List<dynamic> data = response;
      final newNotifications = data.map((json) => NotificationModel.fromJson(json)).toList();

      if (page == 1) {
        notifications.assignAll(newNotifications);
      } else {
        notifications.addAll(newNotifications);
      }

      unreadCount.value = notifications.where((n) => !n.isRead).length;
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);

      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        notifications[index].isRead = true;
        notifications.refresh();
        unreadCount.value = notifications.where((n) => !n.isRead).length;
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final userId = _storage.userId;
      if (userId == null) return;

      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);

      for (var notification in notifications) {
        notification.isRead = true;
      }
      notifications.refresh();
      unreadCount.value = 0;
    } catch (e) {
      debugPrint('Error marking all as read: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .delete()
          .eq('id', notificationId);

      notifications.removeWhere((n) => n.id == notificationId);
      unreadCount.value = notifications.where((n) => !n.isRead).length;
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  Future<void> createNotification({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    String? relatedId,
  }) async {
    try {
      await _supabase.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'body': body,
        'type': type.toString().split('.').last,
        'related_id': relatedId,
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Refresh notifications
      await fetchNotifications();

      // Show in-app notification
      _showInAppNotification(NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        title: title,
        body: body,
        type: type,
        relatedId: relatedId,
        isRead: false,
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('Error creating notification: $e');
    }
  }

  void _showInAppNotification(NotificationModel notification) {
    Get.snackbar(
      notification.title,
      notification.body,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 4),
      backgroundColor: notification.type.getColor().withOpacity(0.1),
      colorText: notification.type.getColor(),
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      icon: Icon(
        notification.type.getIcon(),
        color: notification.type.getColor(),
      ),
      mainButton: TextButton(
        onPressed: () {
          Get.back();
          _onNotificationTap(notification);
        },
        child: Text(
          'View',
          style: TextStyle(color: notification.type.getColor()),
        ),
      ),
    );
  }

  void _onNotificationTap(NotificationModel notification) {
    markAsRead(notification.id);

    switch (notification.type) {
      case NotificationType.jobAlert:
        Get.toNamed('/job-details', arguments: {'jobId': notification.relatedId});
        break;
      case NotificationType.applicationUpdate:
        Get.toNamed('/my-applications');
        break;
      case NotificationType.message:
        Get.toNamed('/chat', arguments: {'conversationId': notification.relatedId});
        break;
      case NotificationType.interview:
        Get.toNamed('/application-status');
        break;
      default:
        break;
    }
  }

  void dispose() {
    _notificationsChannel?.unsubscribe();
  }
}

enum NotificationType {
  jobAlert,
  applicationUpdate,
  message,
  interview,
  system;

  String get displayName {
    switch (this) {
      case NotificationType.jobAlert:
        return 'Job Alert';
      case NotificationType.applicationUpdate:
        return 'Application Update';
      case NotificationType.message:
        return 'New Message';
      case NotificationType.interview:
        return 'Interview';
      case NotificationType.system:
        return 'System';
    }
  }

  IconData getIcon() {
    switch (this) {
      case NotificationType.jobAlert:
        return Icons.work;
      case NotificationType.applicationUpdate:
        return Icons.description;
      case NotificationType.message:
        return Icons.message;
      case NotificationType.interview:
        return Icons.people;
      case NotificationType.system:
        return Icons.notifications;
    }
  }

  Color getColor() {
    switch (this) {
      case NotificationType.jobAlert:
        return Colors.blue;
      case NotificationType.applicationUpdate:
        return Colors.green;
      case NotificationType.message:
        return Colors.orange;
      case NotificationType.interview:
        return Colors.purple;
      case NotificationType.system:
        return Colors.grey;
    }
  }
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final String? relatedId;
  bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedId,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      body: json['body'],
      type: _getNotificationType(json['type']),
      relatedId: json['related_id'],
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  static NotificationType _getNotificationType(String type) {
    switch (type) {
      case 'jobAlert':
        return NotificationType.jobAlert;
      case 'applicationUpdate':
        return NotificationType.applicationUpdate;
      case 'message':
        return NotificationType.message;
      case 'interview':
        return NotificationType.interview;
      default:
        return NotificationType.system;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type.toString().split('.').last,
      'related_id': relatedId,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }
}