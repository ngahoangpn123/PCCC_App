import 'package:flutter/material.dart';
import '../../../core/di/locator.dart';
import '../../../core/legal/responsibility_summary.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_body.dart';
import '../../facility/models/dossier.dart';
import '../../facility/models/facility.dart';
import '../../facility/screens/dossier_detail_screen.dart';
import '../../profile/models/user_account.dart';
import '../../profile/screens/facility_switch_screen.dart';
import '../../calendar/models/calendar_event.dart';
import '../../calendar/screens/calendar_screen.dart';

typedef _HomeData = (UserAccount, Facility, List<Dossier>, List<CalendarEvent>, List<ResponsibilityItem>);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab, this.headerAction});
  final ValueChanged<int> onOpenTab;
  final Widget? headerAction;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future = _load();
  bool _showAll = false;

  Future<_HomeData> _load() async {
    final account = await Locator.profile.getAccount();
    final facility = await Locator.facility.getFacility(AppSession.instance.currentFacilityId);
    final docs = await Locator.facility.getDossiers();
    final events = await Locator.calendar.getEvents();
    final items = summarizeResponsibilities(docs, await Locator.training.getSessions(), await Locator.team.getMembers(), await Locator.equipment.getEquipment(), await Locator.drills.getDrills());
    return (account, facility, docs, events, items);
  }

  Future<void> _open(Widget screen) async {
    await pushScreen(context, screen);
    if (mounted) setState(() => _future = _load());
  }

  void _responsibilities(List<ResponsibilityItem> items) {
    showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (sheet) => SafeArea(child: ListView(children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('Trách nhiệm PCCC & CNCH', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      for (final item in items) ListTile(title: Text(item.title), subtitle: Text(switch (item.state) { ResponsibilityState.done => 'Đã thực hiện (mẫu)', ResponsibilityState.pending => 'Chưa thực hiện', ResponsibilityState.overdue => 'Quá hạn' }), trailing: const Icon(Icons.chevron_right), onTap: () { Navigator.pop(sheet); widget.onOpenTab(item.tab); }),
    ])));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(bottom: false, child: AsyncBody<_HomeData>(future: _future, builder: (context, data) {
      final (account, facility, docs, events, items) = data;
      final done = docs.where((d) => d.isComplete).length;
      final overdue = docs.where((d) => d.isOverdue).length;
      final ratio = docs.isEmpty ? 0.0 : done / docs.length;
      final tasks = <({String title, String label, IconData icon, Color color, DateTime? due, VoidCallback action})>[
        for (final d in docs.where((d) => !d.isComplete)) (title: d.title, label: d.dueDate == null ? d.internalLabel : '${d.internalLabel} · ${dueText(d.dueDate!)}', icon: Icons.description_outlined, color: d.internalColor, due: d.dueDate, action: () { _open(DossierDetailScreen(dossierId: d.id)); }),
        for (final e in events.where((e) => e.kind == EventKind.maintenance && daysFromToday(e.date) <= 7)) (title: e.title, label: dueText(e.date), icon: Icons.build_outlined, color: daysFromToday(e.date) < 0 ? AppColors.danger : AppColors.warning, due: e.date, action: () async { await openEventTarget(context, e); if (mounted) setState(() => _future = _load()); }),
      ]..sort((a,b) => (a.due ?? DateTime(2100)).compareTo(b.due ?? DateTime(2100)));
      return ListView(padding: EdgeInsets.zero, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: const BoxDecoration(color: AppColors.primaryDark, borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.verified_user_outlined, color: Colors.white)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('PCCC & CNCH', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)), Text('Hệ thống quản lý cơ sở', style: TextStyle(color: Colors.white70, fontSize: 12))])),
              if (widget.headerAction != null) IconButtonTheme(data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: Colors.white)), child: widget.headerAction!),
            ]),
            const SizedBox(height: 18),
            const Text('Xin chào,', style: TextStyle(color: Colors.white70)),
            Text(account.name, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
            Text(account.role, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 14),
            Material(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(14), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('CƠ SỞ ĐANG QUẢN LÝ', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: .6)), const SizedBox(height: 4), Text(facility.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))]), subtitle: Text('${facility.code} · ${facility.address}', style: const TextStyle(color: Colors.white70, fontSize: 12)), trailing: const Icon(Icons.expand_more, color: Colors.white), onTap: () => _open(const FacilitySwitchScreen()))),
          ]),
        ),
        Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Tiến độ thực hiện', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
            InkWell(onTap: () => widget.onOpenTab(2), child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Hồ sơ đầy đủ', style: TextStyle(fontWeight: FontWeight.w600)),
                Text('$done/${docs.length}', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: docs.isNotEmpty && done == docs.length ? AppColors.success : AppColors.danger)),
                Text('${docs.length - done - overdue} còn thiếu · $overdue quá hạn', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 8), const Text('Xem hồ sơ →', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
              ])),
              SizedBox(width: 86, height: 86, child: Stack(alignment: Alignment.center, children: [SizedBox.expand(child: CircularProgressIndicator(value: ratio, strokeWidth: 8, backgroundColor: AppColors.goldLight, color: AppColors.primary)), Text('${(ratio * 100).round()}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])),
            ])),
            const SizedBox(height: 16), const Divider(), const SizedBox(height: 8),
            ListTile(contentPadding: EdgeInsets.zero, title: const Text('Trách nhiệm', style: TextStyle(fontWeight: FontWeight.w600)), trailing: const Icon(Icons.chevron_right), onTap: () => _responsibilities(items)),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (state,label,color) in [(ResponsibilityState.done,'Đã thực hiện',AppColors.success),(ResponsibilityState.pending,'Chưa thực hiện',AppColors.neutral),(ResponsibilityState.overdue,'Quá hạn',AppColors.danger)]) Expanded(child: Column(children: [Text('${items.where((i) => i.state == state).length}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))]))]),
            const SizedBox(height: 12), const Text('Dữ liệu mẫu · Chưa xác minh diện áp dụng\n2 nhóm sự cố chưa đánh giá', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ]))),
          const SizedBox(height: 24),
          Row(children: [Expanded(child: Text('Cần hoàn thành', style: Theme.of(context).textTheme.titleLarge)), Text('${tasks.length} việc', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))]),
          const SizedBox(height: 12),
          Card(child: Column(children: [
            if (tasks.isEmpty) const ListTile(title: Text('Không có việc cần xử lý')),
            for (final task in (_showAll ? tasks : tasks.take(3))) ...[
              ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: task.color.withValues(alpha: .09), borderRadius: BorderRadius.circular(12)), child: Icon(task.icon, color: task.color)), title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(task.label, style: TextStyle(color: task.color, fontSize: 13)), trailing: const Icon(Icons.chevron_right), onTap: task.action),
              const Divider(indent: 16, endIndent: 16),
            ],
            if (tasks.length > 3) Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => setState(() => _showAll = !_showAll), child: Text(_showAll ? 'Thu gọn' : 'Xem tất cả')))),
          ])),
        ])),
      ]);
    })),
  );
}
