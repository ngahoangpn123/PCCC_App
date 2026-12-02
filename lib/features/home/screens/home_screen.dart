import 'package:flutter/material.dart';
import '../../../core/di/locator.dart';
import '../../../core/legal/responsibility_summary.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../facility/models/dossier.dart';
import '../../facility/screens/dossier_detail_screen.dart';
import '../../profile/screens/facility_switch_screen.dart';
import '../../calendar/models/calendar_event.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../../core/utils/formatters.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab, this.headerAction});
  final ValueChanged<int> onOpenTab;
  final Widget? headerAction;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  late Future<(List<Dossier>,List<CalendarEvent>,List<ResponsibilityItem>)> _future = _load();
  Future<(List<Dossier>,List<CalendarEvent>,List<ResponsibilityItem>)> _load() async {
    final docs = await Locator.facility.getDossiers();
    final events = await Locator.calendar.getEvents();
    final items = summarizeResponsibilities(docs, await Locator.training.getSessions(), await Locator.team.getMembers(), await Locator.equipment.getEquipment(), await Locator.drills.getDrills());
    return (docs, events, items);
  }
  Future<void> _open(Widget screen) async { await pushScreen(context, screen); if (mounted) setState(() => _future = _load()); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('PCCC App'), actions: [if (widget.headerAction != null) widget.headerAction!]),
    body: AsyncBody<(List<Dossier>,List<CalendarEvent>,List<ResponsibilityItem>)>(future: _future, builder: (context, data) {
      final (docs, events, items) = data;
      final done = docs.where((d) => d.isComplete).length;

      final pending = docs.where((d) => !d.isComplete).toList()..sort((a,b) => (a.dueDate ?? DateTime(2100)).compareTo(b.dueDate ?? DateTime(2100)));
      return ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: ListTile(leading: const Icon(Icons.business), title: Text(AppSession.instance.currentFacilityName), trailing: const Icon(Icons.swap_horiz), onTap: () => _open(const FacilitySwitchScreen()))),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Tiến độ hồ sơ'), Text('$done/${docs.length}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: docs.isNotEmpty && done == docs.length ? AppColors.success : AppColors.danger)), LinearProgressIndicator(value: docs.isEmpty ? 0 : done/docs.length), const Text('Danh mục mẫu, chưa xác minh điều kiện áp dụng'), TextButton(onPressed: () => widget.onOpenTab(1), child: const Text('Xem hồ sơ'))]))),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Trách nhiệm PCCC & CNCH'), const Text('Tiêu chí mẫu; chưa xác minh điều kiện áp dụng. Hai nhóm sự cố chưa đánh giá.'), for (final (state,label,color) in [(ResponsibilityState.done,'Đã thực hiện',AppColors.success),(ResponsibilityState.pending,'Chưa thực hiện',AppColors.neutral),(ResponsibilityState.overdue,'Quá hạn',AppColors.danger)]) Text('$label: ${items.where((i) => i.state == state).length}', style: TextStyle(color: color)), TextButton(onPressed: () => showModalBottomSheet<void>(context: context, builder: (c) => SafeArea(child: ListView(children: [for (final i in items) ListTile(title: Text(i.title), subtitle: Text(switch(i.state) { ResponsibilityState.done => 'Đã thực hiện (mẫu)', ResponsibilityState.pending => 'Chưa thực hiện', ResponsibilityState.overdue => 'Quá hạn' }), onTap: () { Navigator.pop(c); widget.onOpenTab(i.tab); })]))), child: const Text('Xem chi tiết trách nhiệm'))]))),
        Text('Việc cần xử lý', style: Theme.of(context).textTheme.titleLarge),
        for (final d in pending) Card(child: ListTile(title: Text(d.title), subtitle: Text(d.internalLabel, style: TextStyle(color: d.internalColor)), trailing: const Icon(Icons.chevron_right), onTap: () => _open(DossierDetailScreen(dossierId: d.id)))),
        for (final e in events.where((e) => e.kind == EventKind.maintenance && daysFromToday(e.date) <= 7)) EventTile(event: e, showDate: true, onTap: () async { await openEventTarget(context,e); if (mounted) setState(() => _future = _load()); }),
      ]);
    }));
}
