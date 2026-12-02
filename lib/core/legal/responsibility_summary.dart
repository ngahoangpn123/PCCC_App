import '../../features/facility/models/dossier.dart';
import '../../features/training/models/training.dart';
import '../../features/team/models/member.dart';
import '../../features/equipment/models/equipment.dart';
import '../../features/drills/models/drill.dart';
import '../utils/formatters.dart';

enum ResponsibilityState { pending, done, overdue }
class ResponsibilityItem {
  const ResponsibilityItem(this.title, this.state, this.tab);
  final String title;
  final ResponsibilityState state;
  final int tab;
}
/// Chỉ là các tiêu chí theo dõi mẫu; không xác nhận nghĩa vụ pháp lý.
List<ResponsibilityItem> summarizeResponsibilities(List<Dossier> docs, List<TrainingSession> sessions, List<Member> members, List<Equipment> equipment, List<Drill> drills) {
  ResponsibilityState state(bool done, [bool late = false]) => done ? ResponsibilityState.done : late ? ResponsibilityState.overdue : ResponsibilityState.pending;
  ResponsibilityState doc(String code) {
    final matches = docs.where((d) => d.formCode == code);
    return state(matches.isNotEmpty && matches.every((d) => d.isComplete), matches.any((d) => d.isOverdue));
  }
  bool activity(bool dissemination) => sessions.any((s) => (s.kind == sessionKinds.last) == dissemination && s.status == SessionStatus.done && s.attendance.any((a) => a.present) && s.attachments.isNotEmpty);
  return [
    ResponsibilityItem('Tuyên truyền, phổ biến và huấn luyện', state(activity(true) && activity(false)), 3),
    ResponsibilityItem('Tổ chức lực lượng và phân công', state(members.any((m) => m.status == MemberStatus.active && m.duty.trim().isNotEmpty)), 1),
    ResponsibilityItem('Ban hành và phổ biến nội quy', state(false), 2),
    ResponsibilityItem('Kiểm tra, giám sát và khắc phục', doc('PC02'), 2),
    ResponsibilityItem('Duy trì điều kiện an toàn', state(false), 2),
    ResponsibilityItem('Trang bị phương tiện', state(false), 1),
    ResponsibilityItem('Bảo quản và bảo dưỡng', state(equipment.isNotEmpty && equipment.every((e) => e.status == EquipmentStatus.ok && e.records.isNotEmpty && daysFromToday(e.nextCheck) >= 0), equipment.any((e) => daysFromToday(e.nextCheck) < 0)), 1),
    ResponsibilityItem('Phương án và thực tập', state(doc('PC06') == ResponsibilityState.done && drills.any((d) => d.result.trim().isNotEmpty && d.attachments.isNotEmpty && d.fixes.every((f) => f.done)), drills.any((d) => d.fixes.any((f) => !f.done && daysFromToday(f.due) < 0))), 2),
    ResponsibilityItem('Lập và quản lý hồ sơ', state(docs.isNotEmpty && docs.every((d) => d.isComplete), docs.any((d) => d.isOverdue)), 2),
    ResponsibilityItem('Khai báo và cập nhật thông tin', doc('PC01'), 2),
  ];
}
