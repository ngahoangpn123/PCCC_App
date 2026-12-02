import '../../../core/mock/mock_database.dart';
import '../models/app_notification.dart';
import '../../calendar/data/calendar_repository.dart';
import '../../calendar/models/calendar_event.dart';
import '../../../core/session/app_session.dart';
import '../../../core/utils/formatters.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications();
  Future<AppNotification> getNotification(String id);
  Future<int> unreadCount();
  Future<void> markRead(String id);
  Future<void> markAllRead();

  /// Đánh dấu đã xử lý. Khi có backend, việc này nên do hệ thống tự làm
  /// khi điều kiện hoàn thành được đáp ứng (vd: thiết bị đã sửa xong).
  /// [resultNote] kết quả xử lý, [evidence] minh chứng (bắt buộc ở giao diện).
  Future<void> markResolved(String id, {String resultNote = '', List<String> evidence = const []});
}

class MockNotificationRepository implements NotificationRepository {
  final _db = MockDatabase.instance;

  Future<void> _sync() async {
    final facility = AppSession.instance.currentFacilityId;
    final events = await MockCalendarRepository().getEvents();
    if (facility != AppSession.instance.currentFacilityId) return;
    final active = <String>{};
    for (final e in events) {
      final days = daysFromToday(e.date);
      final deadline = e.kind == EventKind.deadline || e.kind == EventKind.maintenance;
      if (days > 7 || (!deadline && days < 0)) continue;
      final id = 'auto-${e.kind.name}-${e.refId}-${dateOnly(e.date).toIso8601String()}-${days < 0 ? "late" : "soon"}';
      active.add(id);
      if (_db.notifications.any((n) => n.id == id)) continue;
      _db.notifications.add(AppNotification(id: id, title: '${days < 0 ? "Quá hạn" : "Sắp tới"}: ${e.title}', body: '${fmtDate(e.date)} · ${e.subtitle}', category: days < 0 ? NotifCategory.urgent : deadline ? NotifCategory.upcoming : NotifCategory.schedule, priority: days < 0 ? NotifPriority.high : NotifPriority.medium, createdAt: DateTime.now(), dueDate: e.date, target: switch(e.kind) { EventKind.deadline => NotifTarget.dossier, EventKind.maintenance => NotifTarget.equipment, EventKind.training => NotifTarget.training, EventKind.drill => NotifTarget.drill, _ => NotifTarget.none }, targetId: e.refId));
    }
    _db.notifications.removeWhere((n) => n.id.startsWith('auto-') && !active.contains(n.id));
  }
  @override
  Future<List<AppNotification>> getNotifications() async {
    await _sync();
    final list = _db.notifications.where((n) => n.id.startsWith('auto-')).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return mockDelay(list);
  }

  @override
  Future<AppNotification> getNotification(String id) =>
      mockDelay(_db.notifications.firstWhere((n) => n.id == id));

  @override
  Future<int> unreadCount() async => (await getNotifications()).where((n) => !n.read).length;

  @override
  Future<void> markRead(String id) async {
    _db.notifications.firstWhere((n) => n.id == id).read = true;
    await mockDelay(null);
  }

  @override
  Future<void> markAllRead() async {
    for (final n in _db.notifications) {
      n.read = true;
    }
    await mockDelay(null);
  }

  @override
  Future<void> markResolved(String id, {String resultNote = '', List<String> evidence = const []}) async {
    final n = _db.notifications.firstWhere((n) => n.id == id);
    n.resolved = true;
    n.resultNote = resultNote;
    n.evidence.addAll(evidence);
    n.read = true;
    await mockDelay(null);
  }
}

class SupabaseNotificationRepository implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Chưa nối Supabase');
}
